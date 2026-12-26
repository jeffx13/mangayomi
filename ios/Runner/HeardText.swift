import AVFoundation
import Foundation
import Speech

/// Listens to a stretch of an audio file on the device and says what is spoken
/// when, so an audiobook can follow its book's text. Needs iOS 26 or macOS 26;
/// Apple's model for the language is fetched once and shared by all apps.
@available(iOS 26.0, macOS 26.0, *)
enum HeardText {
  struct Piece {
    let text: String
    let from, to: Double

    var values: [String: Any] { ["text": text, "from": from, "to": to] }
  }

  struct Failure: LocalizedError {
    let code, message: String
    var errorDescription: String? { message }
  }

  /// Apple's listener for long speech, else the one dictation uses: older
  /// devices have only that, and it knows more languages.
  private enum Listener {
    case speech(SpeechTranscriber), dictation(DictationTranscriber)

    init(_ language: String) async throws {
      let wanted = Locale(identifier: language)
      if SpeechTranscriber.isAvailable, let locale = await SpeechTranscriber.supportedLocale(equivalentTo: wanted) {
        self = .speech(SpeechTranscriber(
          locale: locale, transcriptionOptions: [], reportingOptions: [], attributeOptions: [.audioTimeRange]
        ))
      } else if let locale = await DictationTranscriber.supportedLocale(equivalentTo: wanted) {
        self = .dictation(DictationTranscriber(
          locale: locale, contentHints: [], transcriptionOptions: [], reportingOptions: [],
          attributeOptions: [.audioTimeRange]
        ))
      } else {
        throw Failure(code: "language", message: "This device can't listen to \(language)")
      }
    }

    var module: any SpeechModule {
      switch self {
      case .speech(let one): return one
      case .dictation(let one): return one
      }
    }

    func each(_ said: (AttributedString, CMTimeRange) async -> Void) async throws {
      switch self {
      case .speech(let one): for try await result in one.results where result.isFinal { await said(result.text, result.range) }
      case .dictation(let one): for try await result in one.results where result.isFinal { await said(result.text, result.range) }
      }
    }
  }

  static func languages() async -> [String] {
    var all = await DictationTranscriber.supportedLocales
    if SpeechTranscriber.isAvailable { all += await SpeechTranscriber.supportedLocales }
    return Set(all.map { $0.identifier(.bcp47) }).sorted()
  }

  /// Fetches Apple's model for the language if it isn't here yet.
  static func prepare(_ language: String, progress: @escaping @Sendable (Double) -> Void) async throws {
    let module = try await Listener(language).module
    guard let request = try await AssetInventory.assetInstallationRequest(supporting: [module]) else { return }
    let watch = request.progress.observe(\.fractionCompleted) { now, _ in progress(now.fractionCompleted) }
    defer { watch.invalidate() }
    try await request.downloadAndInstall()
  }

  /// Seconds are the file's own. Returns up to where it listened.
  static func hear(
    _ path: String, language: String, from: Double, to: Double?, heard: @escaping @Sendable ([Piece]) async -> Void
  ) async throws -> Double {
    let listener = try await Listener(language)
    guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [listener.module]) else {
      throw Failure(code: "model", message: "Apple's model for \(language) is missing")
    }
    let stretch = try Stretch(path, from: from, to: to, format: format)
    let analyzer = SpeechAnalyzer(modules: [listener.module], options: .init(priority: .utility, modelRetention: .lingering))
    let listening = Task {
      try await listener.each { text, range in
        let said = pieces(of: text, in: range)
        if !said.isEmpty { await heard(said) }
      }
    }
    do {
      try await withTaskCancellationHandler {
        // Pulled a second at a time: a whole chapter would fill the memory.
        let sound = AsyncStream(unfolding: { stretch.next() })
        if let last = try await analyzer.analyzeSequence(sound) {
          try await analyzer.finalizeAndFinish(through: last)
        } else {
          await analyzer.cancelAndFinishNow()
        }
      } onCancel: {
        Task { await analyzer.cancelAndFinishNow() }
      }
      try await listening.value
    } catch {
      listening.cancel()
      throw error
    }
    try Task.checkCancellation()
    if let failure = stretch.failure { throw failure }
    return stretch.position
  }

  /// The words of a result with their own times, as far as it gives them.
  private static func pieces(of whole: AttributedString, in range: CMTimeRange) -> [Piece] {
    let timed = whole.runs.compactMap { run -> Piece? in
      guard let range = run.audioTimeRange else { return nil }
      return Piece(text: String(whole[run.range].characters), from: range.start.seconds, to: range.end.seconds)
    }
    if !timed.isEmpty { return timed }
    let text = String(whole.characters)
    return text.isEmpty ? [] : [Piece(text: text, from: range.start.seconds, to: range.end.seconds)]
  }

  /// A stretch of the file in the format the analyzer wants, read on demand.
  private final class Stretch: @unchecked Sendable {
    private let file: AVAudioFile
    private let format: AVAudioFormat
    private let converter: AVAudioConverter?
    private let from: Double
    private let end: AVAudioFramePosition
    private var started = false
    private(set) var failure: Error?

    private var rate: Double { file.processingFormat.sampleRate }
    var position: Double { Double(file.framePosition) / rate }

    init(_ path: String, from: Double, to: Double?, format: AVAudioFormat) throws {
      file = try AVAudioFile(forReading: URL(fileURLWithPath: path))
      self.format = format
      self.from = from
      let rate = file.processingFormat.sampleRate
      end = min(file.length, to.map { AVAudioFramePosition($0 * rate) } ?? file.length)
      if file.processingFormat == format {
        converter = nil
      } else {
        converter = AVAudioConverter(from: file.processingFormat, to: format)
        guard converter != nil else { throw Failure(code: "sound", message: "The sound can't be converted") }
        // Priming would shift all times.
        converter?.primeMethod = .none
      }
      if from > 0 { file.framePosition = min(end, AVAudioFramePosition(from * rate)) }
    }

    func next() -> AnalyzerInput? {
      let left = end - file.framePosition
      guard failure == nil, left > 0,
            let read = AVAudioPCMBuffer(
              pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(min(left, AVAudioFramePosition(rate)))
            )
      else { return nil }
      do {
        try file.read(into: read, frameCount: read.frameCapacity)
        guard read.frameLength > 0 else { return nil }
        let sound = try converter.map { try convert(read, $0) } ?? read
        let first = !started
        started = true
        return AnalyzerInput(
          buffer: sound, bufferStartTime: first ? CMTime(seconds: from, preferredTimescale: 48000) : nil
        )
      } catch {
        failure = error
        return nil
      }
    }

    private func convert(_ read: AVAudioPCMBuffer, _ converter: AVAudioConverter) throws -> AVAudioPCMBuffer {
      let room = AVAudioFrameCount((Double(read.frameLength) * format.sampleRate / rate).rounded(.up)) + 64
      guard let sound = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: room) else {
        throw Failure(code: "sound", message: "No memory for the sound")
      }
      var given = false
      var error: NSError?
      converter.convert(to: sound, error: &error) { _, status in
        status.pointee = given ? .noDataNow : .haveData
        defer { given = true }
        return given ? nil : read
      }
      if let error { throw error }
      return sound
    }
  }
}

#if canImport(Flutter) || canImport(FlutterMacOS)
#if canImport(Flutter)
import Flutter
#else
import FlutterMacOS
#endif

/// The channel: "languages", "prepare", "hear" and "stop" from Dart, "model"
/// and "heard" to it.
@MainActor
final class HeardTextChannel {
  static let shared = HeardTextChannel()

  private var channel: FlutterMethodChannel?
  private var work: Task<Void, Never>?

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "com.kodjodevf.mangayomi.heard_text", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in self.handle(call, result) }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    guard #available(iOS 26.0, macOS 26.0, *) else {
      return result(call.method == "languages" ? [String]() : FlutterError(code: "system", message: nil, details: nil))
    }
    let arguments = call.arguments as? [String: Any] ?? [:]
    let language = arguments["language"] as? String ?? ""
    switch call.method {
    case "languages":
      Task { result(await HeardText.languages()) }
    case "prepare":
      run(result) {
        try await HeardText.prepare(language) { part in
          Task { @MainActor in self.channel?.invokeMethod("model", arguments: part) }
        }
        return nil
      }
    case "hear":
      let path = arguments["path"] as? String ?? ""
      let from = arguments["from"] as? Double ?? 0
      let to = arguments["to"] as? Double
      run(result) {
        try await HeardText.hear(path, language: language, from: from, to: to) { pieces in
          await MainActor.run {
            self.channel?.invokeMethod("heard", arguments: ["path": path, "pieces": pieces.map(\.values)])
          }
        }
      }
    case "stop":
      work?.cancel()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// One at a time: what comes next ends the one before.
  private func run(_ result: @escaping FlutterResult, _ body: @escaping @MainActor () async throws -> Any?) {
    let before = work
    before?.cancel()
    work = Task {
      await before?.value
      do {
        result(try await body())
      } catch is CancellationError {
        result(FlutterError(code: "stopped", message: nil, details: nil))
      } catch {
        var code = "sound"
        if #available(iOS 26.0, macOS 26.0, *), let failure = error as? HeardText.Failure { code = failure.code }
        result(FlutterError(code: code, message: error.localizedDescription, details: nil))
      }
    }
  }
}
#endif
