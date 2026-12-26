import Flutter
import UIKit
import UniformTypeIdentifiers
import os

/// Info.plist has LSSupportsOpeningDocumentsInPlace NO: in place, an install
/// under another App ID is dropped silently by UIKit. Dart hears of every file.
enum OpenedFiles {
  static var channel: FlutterMethodChannel?
  static var pending: [[String: String]] = []

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let openedFiles = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.opened_files",
      binaryMessenger: messenger
    )
    openedFiles.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "take" {
        result(pending)
        pending.removeAll()
      } else if call.method == "pick", let args = call.arguments as? [String: Any] {
        pick(
          extensions: args["extensions"] as? [String] ?? [],
          inPlace: args["inPlace"] as? [String] ?? [],
          result: result
        )
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    channel = openedFiles
  }

  private static var picker: Picker?
  /// Files played where they lie stay reachable until others are picked.
  private static var held: [URL] = []

  private static func pick(extensions: [String], inPlace: [String], result: @escaping FlutterResult) {
    var presenter = UIApplication.shared.foremostWindow?.rootViewController
    while let shown = presenter?.presentedViewController, !shown.isBeingDismissed {
      presenter = shown
    }
    guard let presenter else {
      result([])
      return
    }
    let types = extensions.compactMap { UTType(filenameExtension: $0) }
    let controller = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: false)
    controller.allowsMultipleSelection = true
    picker?.done([])
    let delegate = Picker { urls in
      picker = nil
      if urls.isEmpty {
        result([])
        return
      }
      held.forEach { $0.stopAccessingSecurityScopedResource() }
      held = []
      let described = urls.map { url -> (URL, Bool, Bool) in
        let stays = inPlace.contains(url.pathExtension.lowercased())
        let scoped = url.startAccessingSecurityScopedResource()
        if stays && scoped { held.append(url) }
        return (url, stays, scoped)
      }
      DispatchQueue.global(qos: .userInitiated).async {
        var results: [[String: String]] = []
        for (url, stays, scoped) in described {
          results.append(stays ? reach(url) : copyIn(url))
          if scoped && !stays { url.stopAccessingSecurityScopedResource() }
        }
        DispatchQueue.main.async { result(results) }
      }
    }
    picker = delegate
    controller.delegate = delegate
    controller.presentationController?.delegate = delegate
    presenter.present(controller, animated: true)
  }

  /// A file left where it is: a coordinated read downloads one iCloud keeps
  /// off the device.
  private static func reach(_ url: URL) -> [String: String] {
    let name = url.lastPathComponent
    var path: String?
    var refused: NSError?
    NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &refused) { readable in
      path = readable.path
    }
    guard let path else {
      return ["name": name, "error": refused?.localizedDescription ?? ""]
    }
    let size = (try? FileManager.default.attributesOfItem(atPath: path))?[.size] as? NSNumber
    return ["name": name, "path": path, "size": size?.stringValue ?? "0"]
  }

  static func take(_ contexts: Set<UIOpenURLContext>) {
    take(contexts.map { (url: $0.url, inPlace: $0.options.openInPlace) })
  }

  static func take(_ opened: [(url: URL, inPlace: Bool)]) {
    let files = opened.filter { $0.url.isFileURL }
    guard !files.isEmpty else { return }
    // Access is granted for this call: start it now and stop once copied.
    let accessed = files.map { $0.url.startAccessingSecurityScopedResource() }
    let described = files.map { "\($0.url.path) inPlace=\($0.inPlace)" }.joined(separator: ", ")
    nativeLog.notice("[OpenedFiles] opened \(described, privacy: .public)")
    DispatchQueue.global(qos: .userInitiated).async {
      var results: [[String: String]] = []
      for (file, scoped) in zip(files, accessed) {
        results.append(copyIn(file.url))
        if scoped { file.url.stopAccessingSecurityScopedResource() }
        // Remove the copy iOS made for the app (Documents/Inbox).
        if !file.inPlace {
          try? FileManager.default.removeItem(at: file.url)
        }
      }
      DispatchQueue.main.async {
        pending.append(contentsOf: results)
        channel?.invokeMethod("opened", arguments: nil)
      }
    }
  }

  /// A coordinated read downloads a file iCloud keeps off the device; asking
  /// writers to save first fails for files opened from Files.
  private static func copyIn(_ url: URL) -> [String: String] {
    let name = url.lastPathComponent
    let dir = FileManager.default.temporaryDirectory
      .appendingPathComponent("Opened", isDirectory: true)
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let target = dir.appendingPathComponent(name)
    var failure: Error?
    do {
      try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
      var refused: NSError?
      NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &refused) { readable in
        do {
          try FileManager.default.copyItem(at: readable, to: target)
        } catch {
          failure = error
        }
      }
      if let refused {
        nativeLog.error("[OpenedFiles] coordination refused name=\(name, privacy: .public) error=\(refused.localizedDescription, privacy: .public)")
        try FileManager.default.copyItem(at: url, to: target)
      }
    } catch {
      failure = error
    }
    if let failure {
      nativeLog.error("[OpenedFiles] copy failed name=\(name, privacy: .public) error=\(String(describing: failure), privacy: .public)")
      return ["name": name, "error": failure.localizedDescription]
    }
    return ["name": name, "path": target.path]
  }
}

private final class Picker: NSObject, UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  private var answer: (([URL]) -> Void)?

  init(_ answer: @escaping ([URL]) -> Void) {
    self.answer = answer
  }

  /// Once: a swipe down and a cancel can both be told.
  func done(_ urls: [URL]) {
    let answer = self.answer
    self.answer = nil
    answer?(urls)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    done(urls)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    done([])
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    done([])
  }
}
