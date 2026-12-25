import Flutter
import UIKit
import UniformTypeIdentifiers
import os

/// The folders the person picked in Files (LocalDirectoryAccess in Dart),
/// reached again through security-scoped bookmarks.
final class LocalDirectories: NSObject, UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  static let shared = LocalDirectories()

  private let localDirectoryBookmarksKey =
    "com.kodjodevf.mangayomi.local_directory_bookmarks"
  private var localDirectoryPickerResult: FlutterResult?
  private weak var localDirectoryPickerController: UIDocumentPickerViewController?
  private var activeSecurityScopedUrls: [String: URL] = [:]

  func attach(_ messenger: FlutterBinaryMessenger) {
    let localDirectoryChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.local_directory_access",
      binaryMessenger: messenger
    )
    localDirectoryChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "pickDirectory":
        self?.pickLocalDirectory(result: result)
      case "listDirectory":
        guard let args = call.arguments as? Dictionary<String, Any>,
              let path = args["path"] as? String else {
          result(FlutterError(code: "invalid_args", message: "Missing path", details: nil))
          return
        }
        guard let self else {
          result([])
          return
        }
        self.listLocalDirectory(path: path, result: result)
      case "ensureDownloaded":
        guard let args = call.arguments as? Dictionary<String, Any>,
              let path = args["path"] as? String else {
          result(false)
          return
        }
        self?.ensureDownloaded(path: path, result: result)
      case "cancelDownload":
        if let args = call.arguments as? Dictionary<String, Any>,
           let path = args["path"] as? String {
          self?.cancelDownload(path: path)
        }
        result(nil)
      case "fileSize":
        guard let args = call.arguments as? Dictionary<String, Any>,
              let path = args["path"] as? String else {
          result(nil)
          return
        }
        result(self?.localFileSize(path: path))
      case "resolvedPath":
        guard let args = call.arguments as? Dictionary<String, Any>,
              let path = args["path"] as? String else {
          result(nil)
          return
        }
        result(self?.resolvedLocalPath(path: path))
      case "releaseDirectory":
        guard let args = call.arguments as? Dictionary<String, Any>,
              let path = args["path"] as? String else {
          result(nil)
          return
        }
        self?.releaseLocalDirectory(path: path)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
  }

  private func pickLocalDirectory(result: @escaping FlutterResult) {
    // Signed with another App ID, the app can't open folders: the picker's
    // Open would do nothing (see Signing). Dart explains why instead.
    if let signed = Signing.signedAsOtherApp {
      let bundleId = Bundle.main.bundleIdentifier ?? ""
      nativeLog.notice("[LocalDirectoryAccess] no picker: signed as \(signed, privacy: .public), not \(bundleId, privacy: .public)")
      result(FlutterError(
        code: "signed_as_other_app",
        message: "Signed as \(signed), not \(bundleId)",
        details: ["signed": signed, "bundle": bundleId]
      ))
      return
    }
    if localDirectoryPickerResult != nil {
      result(FlutterError(code: "multiple_request", message: "A directory picker is already open", details: nil))
      return
    }

    localDirectoryPickerResult = result
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.folder], asCopy: false)
    picker.allowsMultipleSelection = false
    picker.delegate = self
    picker.presentationController?.delegate = self
    localDirectoryPickerController = picker
    // Present from the topmost view controller: the root can't present while
    // it is already presenting something.
    var presenter = UIApplication.shared.foremostWindow?.rootViewController
    while let shown = presenter?.presentedViewController, !shown.isBeingDismissed {
      presenter = shown
    }
    guard let presenter else {
      localDirectoryPickerResult = nil
      localDirectoryPickerController = nil
      result(FlutterError(
        code: "presentation_failed",
        message: "No active iOS window is available",
        details: nil
      ))
      return
    }
    nativeLog.notice("[LocalDirectoryAccess] picker shown over \(String(describing: type(of: presenter)), privacy: .public)")
    presenter.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    let picked = urls.map(\.path).joined(separator: ", ")
    nativeLog.notice("[LocalDirectoryAccess] picked \(picked, privacy: .public)")
    guard controller === localDirectoryPickerController else { return }
    defer {
      localDirectoryPickerController = nil
      localDirectoryPickerResult = nil
    }
    guard let result = localDirectoryPickerResult,
          let url = urls.first else {
      localDirectoryPickerResult?(nil)
      return
    }
    result(registerSecurityScopedDirectory(url: url))
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    nativeLog.notice("[LocalDirectoryAccess] picker cancelled")
    guard controller === localDirectoryPickerController else { return }
    localDirectoryPickerResult?(nil)
    localDirectoryPickerController = nil
    localDirectoryPickerResult = nil
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    nativeLog.notice("[LocalDirectoryAccess] picker swiped away")
    localDirectoryPickerResult?(nil)
    localDirectoryPickerController = nil
    localDirectoryPickerResult = nil
  }

  private func registerSecurityScopedDirectory(url: URL) -> Any {
    let accessed = url.startAccessingSecurityScopedResource()
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
          isDirectory.boolValue else {
      if accessed {
        url.stopAccessingSecurityScopedResource()
      }
      return FlutterError(code: "not_directory", message: "The selected item is not a directory", details: url.path)
    }

    if !accessed {
      nativeLog.error("[LocalDirectoryAccess] selected directory did not grant security scope path=\(url.path, privacy: .public)")
    }

    let key = Self.canonicalPath(url.path)
    do {
      // Made while the pick's access is open, so the bookmark carries it.
      let bookmark = try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
      var bookmarks = localDirectoryBookmarks()
      bookmarks[key] = bookmark
      UserDefaults.standard.set(bookmarks, forKey: localDirectoryBookmarksKey)
    } catch {
      nativeLog.error("[LocalDirectoryAccess] bookmark save failed path=\(url.path, privacy: .public) error=\(Self.describe(error), privacy: .public)")
      if accessed { url.stopAccessingSecurityScopedResource() }
      return FlutterError(code: "bookmark_failed", message: error.localizedDescription, details: url.path)
    }
    if let held = activeSecurityScopedUrls[key] {
      // A new pick's access replaces the one held, which may have stopped
      // working; the held one is stopped, so each start keeps one stop.
      if accessed {
        for (alias, kept) in activeSecurityScopedUrls where kept == held {
          activeSecurityScopedUrls[alias] = url
        }
        held.stopAccessingSecurityScopedResource()
      }
    } else {
      activeSecurityScopedUrls[key] = url
    }
    return url.path
  }

  /// The folder's entries, or a FlutterError when it can't be listed, so a
  /// lost grant is not taken for an empty folder.
  private func listLocalDirectory(path: String, result: @escaping FlutterResult) {
    // The access dictionaries are main-thread only; the listing itself can
    // block on iCloud or a file provider.
    let access = securityScopedUrl(for: path)
    if access.bookmarkLost {
      result(FlutterError(code: "list_failed", message: "The folder's access was lost", details: path))
      return
    }
    let url = access.url
    DispatchQueue.global(qos: .userInitiated).async {
      let reply = Self.listEntries(path: path, url: url, keepAccessing: access.keepAccessing)
      DispatchQueue.main.async { result(reply) }
    }
  }

  private static func listEntries(path: String, url: URL, keepAccessing: Bool) -> Any {
    // A picked folder stays accessible for the app's lifetime; starting access
    // again on each call would leak a grant every time.
    let accessed = !keepAccessing && url.startAccessingSecurityScopedResource()
    defer {
      if accessed { url.stopAccessingSecurityScopedResource() }
    }

    do {
      let keys: [URLResourceKey] = [
        .isDirectoryKey, .isRegularFileKey, .ubiquitousItemDownloadingStatusKey,
      ]
      let children = try FileManager.default.contentsOfDirectory(
        at: url,
        includingPropertiesForKeys: keys,
        options: []
      )
      // A bookmark's folder may be spelled otherwise than the caller's, who
      // matches by its own spelling; a moved one lists where it now is.
      let base = (canonicalPath(url.path) == canonicalPath(path) ? path : url.path) as NSString
      let entries: [[String: String]] = children.map { child in
        // iCloud Drive lists a file that isn't downloaded as ".Name.ext.icloud";
        // report it as Name.ext, not downloaded.
        let name = child.lastPathComponent
        if name.hasPrefix("."), name.hasSuffix(".icloud"), name.count > 8 {
          let real = String(name.dropFirst().dropLast(".icloud".count))
          return [
            "path": base.appendingPathComponent(real),
            "type": "file",
            "downloaded": "no",
          ]
        }
        var type = "other"
        var downloaded = "yes"
        if let values = try? child.resourceValues(forKeys: Set(keys)) {
          if values.isDirectory == true {
            type = "directory"
          } else if values.isRegularFile == true {
            type = "file"
          }
          if values.ubiquitousItemDownloadingStatus == .notDownloaded {
            downloaded = "no"
          }
        }
        return ["path": base.appendingPathComponent(name), "type": type, "downloaded": downloaded]
      }
      return entries
    } catch {
      nativeLog.error("[LocalDirectoryAccess] list failed path=\(path, privacy: .public) resolved=\(url.path, privacy: .public) scoped=\(keepAccessing, privacy: .public) error=\(describe(error), privacy: .public)")
      return FlutterError(code: "list_failed", message: error.localizedDescription, details: path)
    }
  }

  /// Downloads an iCloud Drive file that isn't on the device, with a
  /// coordinated read off the main thread; returns true once it is readable.
  private func ensureDownloaded(path: String, result: @escaping FlutterResult) {
    let access = securityScopedUrl(for: path)
    let file = access.url
    let coordinator = NSFileCoordinator()
    downloadLock.lock()
    downloadCoordinators[path] = coordinator
    downloadLock.unlock()
    DispatchQueue.global(qos: .userInitiated).async {
      defer {
        self.downloadLock.lock()
        self.downloadCoordinators[path] = nil
        self.downloadLock.unlock()
      }
      let accessed = !access.keepAccessing && file.startAccessingSecurityScopedResource()
      defer {
        if accessed { file.stopAccessingSecurityScopedResource() }
      }
      try? FileManager.default.startDownloadingUbiquitousItem(at: file)
      var readable = false
      var coordinationError: NSError?
      // Without asking apps that have the file open to save first, as
      // OpenedFiles does.
      coordinator.coordinate(readingItemAt: file, options: .withoutChanges, error: &coordinationError) { url in
        readable = FileManager.default.isReadableFile(atPath: url.path)
      }
      if let coordinationError {
        nativeLog.error("[LocalDirectoryAccess] download failed path=\(path, privacy: .public) error=\(coordinationError.localizedDescription, privacy: .public)")
      }
      DispatchQueue.main.async { result(readable) }
    }
  }

  /// The downloads waiting on a coordinated read, by path, so one can be
  /// cancelled; guarded by [downloadLock].
  private var downloadCoordinators: [String: NSFileCoordinator] = [:]
  private let downloadLock = NSLock()

  /// Stops the wait of [ensureDownloaded] for [path]; iCloud goes on
  /// downloading the file.
  private func cancelDownload(path: String) {
    downloadLock.lock()
    let coordinator = downloadCoordinators[path]
    downloadLock.unlock()
    coordinator?.cancel()
  }

  /// The size in bytes of the file at [path], also while iCloud Drive keeps
  /// it off the device (its placeholder records it); nil when not known.
  private func localFileSize(path: String) -> Int? {
    let access = securityScopedUrl(for: path)
    let file = access.url
    let accessed = !access.keepAccessing && file.startAccessingSecurityScopedResource()
    defer {
      if accessed { file.stopAccessingSecurityScopedResource() }
    }
    if let values = try? file.resourceValues(forKeys: [.fileSizeKey, .totalFileSizeKey]),
       let size = values.totalFileSize ?? values.fileSize {
      return size
    }
    let placeholder = file.deletingLastPathComponent()
      .appendingPathComponent("." + file.lastPathComponent + ".icloud")
    if let data = try? Data(contentsOf: placeholder),
       let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
       let size = plist["NSURLFileSizeKey"] as? Int {
      return size
    }
    return nil
  }

  /// Where the bookmark now places [path], after a rename or move in Files; nil
  /// when no bookmark covers it.
  private func resolvedLocalPath(path: String) -> String? {
    let normalized = Self.canonicalPath(path)
    let covered = longestMatchingPrefix(normalized, in: activeSecurityScopedUrls.keys) != nil
      || longestMatchingPrefix(normalized, in: localDirectoryBookmarks().keys) != nil
    guard covered else { return nil }
    let access = securityScopedUrl(for: path)
    return access.bookmarkLost ? nil : access.url.standardizedFileURL.path
  }

  /// Stops access to the folder at [path] and forgets its bookmarks, the
  /// aliases a move left included.
  private func releaseLocalDirectory(path: String) {
    let normalized = Self.canonicalPath(path)
    func within(_ inner: String) -> Bool {
      return inner == normalized || inner.hasPrefix(normalized + "/")
    }
    var bookmarks = localDirectoryBookmarks()
    var keys = Set(activeSecurityScopedUrls.keys).union(bookmarks.keys).filter(within)
    for (key, data) in bookmarks where !keys.contains(key) {
      if let url = resolveBookmark(data, key: key)?.url, within(Self.canonicalPath(url.path)) {
        keys.insert(key)
      }
    }
    var stopped = Set<String>()
    for key in keys {
      bookmarks[key] = nil
      guard let url = activeSecurityScopedUrls.removeValue(forKey: key) else { continue }
      if stopped.insert(Self.canonicalPath(url.path)).inserted {
        url.stopAccessingSecurityScopedResource()
      }
    }
    // A name the folder had before a move holds the same, now stopped, access.
    for (alias, url) in activeSecurityScopedUrls where stopped.contains(Self.canonicalPath(url.path)) {
      activeSecurityScopedUrls[alias] = nil
      bookmarks[alias] = nil
    }
    UserDefaults.standard.set(bookmarks, forKey: localDirectoryBookmarksKey)
    nativeLog.notice("[LocalDirectoryAccess] released path=\(path, privacy: .public) keys=\(keys.count, privacy: .public)")
  }

  /// bookmarkLost: a saved bookmark covers [path] but no longer resolves.
  private func securityScopedUrl(for path: String) -> (url: URL, keepAccessing: Bool, bookmarkLost: Bool) {
    let normalizedPath = Self.canonicalPath(path)
    if let key = longestMatchingPrefix(normalizedPath, in: activeSecurityScopedUrls.keys),
       let rootUrl = activeSecurityScopedUrls[key] {
      return (appendSuffix(from: key, to: normalizedPath, rootUrl: rootUrl), true, false)
    }

    let bookmarks = localDirectoryBookmarks()
    if let key = longestMatchingPrefix(normalizedPath, in: bookmarks.keys),
       let bookmark = bookmarks[key] {
      guard let resolved = resolveBookmark(bookmark, key: key) else {
        return (URL(fileURLWithPath: path), false, true)
      }
      let rootUrl = resolved.url
      // Started once for the app's lifetime, like a newly picked folder.
      guard rootUrl.startAccessingSecurityScopedResource() else {
        nativeLog.error("[LocalDirectoryAccess] bookmark gave no access path=\(key, privacy: .public) resolved=\(rootUrl.path, privacy: .public)")
        return (appendSuffix(from: key, to: normalizedPath, rootUrl: rootUrl), false, false)
      }
      nativeLog.notice("[LocalDirectoryAccess] bookmark opened path=\(key, privacy: .public) resolved=\(rootUrl.path, privacy: .public) stale=\(resolved.stale, privacy: .public)")
      // A folder renamed or moved in Files resolves to its new place. Both
      // paths keep working: the stored one until the app saves the new one.
      let rootKey = Self.canonicalPath(rootUrl.path)
      if resolved.stale || rootKey != key {
        let fresh = (try? rootUrl.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)) ?? bookmark
        var saved = bookmarks
        saved[key] = fresh
        saved[rootKey] = fresh
        UserDefaults.standard.set(saved, forKey: localDirectoryBookmarksKey)
      }
      activeSecurityScopedUrls[key] = rootUrl
      activeSecurityScopedUrls[rootKey] = rootUrl
      return (appendSuffix(from: key, to: normalizedPath, rootUrl: rootUrl), true, false)
    }

    return (URL(fileURLWithPath: path), false, false)
  }

  private func appendSuffix(from rootPath: String, to path: String, rootUrl: URL) -> URL {
    guard path != rootPath else { return rootUrl }
    let suffix = path.dropFirst(rootPath.count).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    guard !suffix.isEmpty else { return rootUrl }
    return rootUrl.appendingPathComponent(suffix)
  }

  private func longestMatchingPrefix(_ path: String, in keys: Dictionary<String, URL>.Keys) -> String? {
    return keys.filter { path == $0 || path.hasPrefix($0 + "/") }.max { $0.count < $1.count }
  }

  private func longestMatchingPrefix(_ path: String, in keys: Dictionary<String, Data>.Keys) -> String? {
    return keys.filter { path == $0 || path.hasPrefix($0 + "/") }.max { $0.count < $1.count }
  }

  private func resolveBookmark(_ data: Data, key: String) -> (url: URL, stale: Bool)? {
    var stale = false
    do {
      let url = try URL(
        resolvingBookmarkData: data,
        options: [],
        relativeTo: nil,
        bookmarkDataIsStale: &stale
      )
      if stale {
        nativeLog.notice("[LocalDirectoryAccess] bookmark is stale path=\(url.path, privacy: .public)")
      }
      return (url, stale)
    } catch {
      nativeLog.error("[LocalDirectoryAccess] bookmark resolve failed path=\(key, privacy: .public) error=\(Self.describe(error), privacy: .public)")
      return nil
    }
  }

  private func localDirectoryBookmarks() -> [String: Data] {
    return UserDefaults.standard.dictionary(forKey: localDirectoryBookmarksKey) as? [String: Data] ?? [:]
  }

  /// [error] as "domain code: description", for the log.
  private static func describe(_ error: Error) -> String {
    let e = error as NSError
    return "\(e.domain) \(e.code): \(e.localizedDescription)"
  }

  /// standardizedFileURL drops a leading /private only where the path can be
  /// seen, which a folder outside the app can't until its bookmark is open.
  private static func canonicalPath(_ path: String) -> String {
    let standard = URL(fileURLWithPath: path).standardized.path
    return standard.hasPrefix("/private/") ? String(standard.dropFirst("/private".count)) : standard
  }
}
