import Flutter
import UIKit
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
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    channel = openedFiles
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
