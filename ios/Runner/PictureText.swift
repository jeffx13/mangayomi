import CoreGraphics
import Foundation
import ImageIO
import Vision

/// Reads the words in a picture on the device: a manga page, a paused video.
enum PictureText {
  /// A line, or a column where text runs from top to bottom. Boxes are left,
  /// top, width and height as parts of the picture.
  struct Line {
    let text: String
    let box: CGRect
    let vertical: Bool
    /// A box for each character of [text]; those of a Latin word share the
    /// word's.
    let letters: [CGRect]

    var values: [String: Any] {
      ["text": text, "box": Self.list(box), "vertical": vertical, "letters": letters.map(Self.list)]
    }

    private static func list(_ r: CGRect) -> [Double] {
      [r.minX, r.minY, r.width, r.height].map { Double($0) }
    }
  }

  struct Unreadable: LocalizedError {
    var errorDescription: String? { "The picture could not be opened" }
  }

  static func languages() -> [String] {
    (try? VNRecognizeTextRequest().supportedRecognitionLanguages()) ?? []
  }

  /// [part] is the stretch of the picture to look at, in parts of it.
  static func read(_ data: Data, languages: [String], part: CGRect? = nil) async throws -> (CGSize, [Line]) {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let whole = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { throw Unreadable() }
    let size = CGSize(width: whole.width, height: whole.height)
    let area = CGRect(origin: .zero, size: size)
    let cut = part.map {
      CGRect(x: $0.minX * size.width, y: $0.minY * size.height, width: $0.width * size.width, height: $0.height * size.height)
        .integral.intersection(area)
    } ?? area
    guard !cut.isEmpty, let image = cut == area ? whole : whole.cropping(to: cut) else { throw Unreadable() }

    let seen: [Seen]
    if #available(iOS 18, macOS 15, *) {
      seen = try await text(image, languages)
    } else {
      seen = try horizontalText(image, languages)
    }
    // Vision counts from the bottom left.
    let place: (CGRect) -> CGRect = { r in
      CGRect(
        x: (cut.minX + r.minX * cut.width) / size.width,
        y: (cut.minY + (1 - r.maxY) * cut.height) / size.height,
        width: r.width * cut.width / size.width,
        height: r.height * cut.height / size.height
      )
    }
    let lines = seen.filter { !$0.text.isEmpty }.map { line in
      Line(
        text: line.text, box: place(line.box),
        vertical: line.text.count > 1 && line.box.height * cut.height > line.box.width * cut.width * 1.3,
        letters: line.text.indices.map { place(line.around($0..<line.text.index(after: $0)) ?? line.box) }
      )
    }
    return (size, lines)
  }

  private struct Seen {
    let text: String
    let box: CGRect
    let around: (Range<String.Index>) -> CGRect?
  }

  /// Without finding the language of each line by itself, it takes Chinese
  /// for Japanese.
  @available(iOS 18, macOS 15, *)
  private static func text(_ image: CGImage, _ languages: [String]) async throws -> [Seen] {
    var request = RecognizeTextRequest()
    request.recognitionLanguages = languages.map { Locale.Language(identifier: $0) }
    request.automaticallyDetectsLanguage = true
    return try await request.perform(on: image, orientation: .up).compactMap { seen in
      seen.topCandidates(1).first.map { best in
        Seen(text: best.string, box: seen.boundingBox.cgRect) { best.boundingBox(for: $0)?.boundingBox.cgRect }
      }
    }
  }

  /// Older systems don't see columns.
  private static func horizontalText(_ image: CGImage, _ languages: [String]) throws -> [Seen] {
    let request = VNRecognizeTextRequest()
    request.recognitionLanguages = languages
    try VNImageRequestHandler(cgImage: image).perform([request])
    return (request.results ?? []).compactMap { seen in
      seen.topCandidates(1).first.map { best in
        Seen(text: best.string, box: seen.boundingBox) { try? best.boundingBox(for: $0)?.boundingBox }
      }
    }
  }
}

#if canImport(Flutter) || canImport(FlutterMacOS)
#if canImport(Flutter)
import Flutter
#else
import FlutterMacOS
#endif

extension PictureText {
  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "com.kodjodevf.mangayomi.picture_text", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let arguments = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "languages":
        result(languages())
      case "read":
        guard let bytes = arguments["bytes"] as? FlutterStandardTypedData else {
          return result(FlutterError(code: "picture", message: "no picture", details: nil))
        }
        let known = Set(languages())
        let wanted = (arguments["languages"] as? [String] ?? []).filter(known.contains)
        let part = (arguments["part"] as? [Double]).map { CGRect(x: $0[0], y: $0[1], width: $0[2], height: $0[3]) }
        Task.detached(priority: .userInitiated) {
          do {
            let (size, lines) = try await read(bytes.data, languages: wanted, part: part)
            let answer: [String: Any] = [
              "width": Int(size.width), "height": Int(size.height), "lines": lines.map(\.values),
            ]
            await MainActor.run { result(answer) }
          } catch {
            await MainActor.run { result(FlutterError(code: "picture", message: error.localizedDescription, details: nil)) }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
#endif
