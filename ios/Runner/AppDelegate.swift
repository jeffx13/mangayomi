import UIKit
import Flutter
import app_links
import AVFoundation
import MediaPlayer
import Libmtorrentserver
import UniformTypeIdentifiers
import Photos
import SwiftUI
import Translation
import NaturalLanguage
import os
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Logger for native messages in the device log. On iOS 26, NSLog output no
/// longer reaches it unless the app runs from Xcode, and Logger values only
/// show when marked public.
let nativeLog = Logger(subsystem: "com.kodjodevf.mangayomi", category: "native")

/// The App ID this install is signed with, when it differs from the bundle
/// ID. Some signing services (Signulous) sign with their own App ID but keep
/// the bundle ID; iOS then refuses the app any file or folder opened in
/// place: the folder picker's Open does nothing, and fileproviderd rejects
/// Files' Open in for a "surprising bundle identifier". Nil when they match,
/// for a wildcard profile, and without a profile (App Store, simulator).
enum Signing {
  static let signedAsOtherApp: String? = {
    guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
          let data = try? Data(contentsOf: url),
          // The profile is a signed plist whose XML is readable as plain text.
          let text = String(data: data, encoding: .isoLatin1),
          let start = text.range(of: "<?xml"),
          let end = text.range(of: "</plist>", range: start.upperBound..<text.endIndex),
          let xml = text[start.lowerBound..<end.upperBound].data(using: .isoLatin1),
          let profile = try? PropertyListSerialization.propertyList(from: xml, format: nil) as? [String: Any],
          let entitlements = profile["Entitlements"] as? [String: Any],
          let appId = entitlements["application-identifier"] as? String,
          let dot = appId.firstIndex(of: "."),
          let bundleId = Bundle.main.bundleIdentifier
    else { return nil }
    let signed = String(appId[appId.index(after: dot)...]) // past the team ID
    if signed == bundleId || signed == "*" { return nil }
    if signed.hasSuffix(".*") && bundleId.hasPrefix(signed.dropLast()) { return nil }
    return signed
  }()
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
  private var activeBackgroundTasks: [String: UIBackgroundTaskIdentifier] = [:]
  private let localDirectoryBookmarksKey =
    "com.kodjodevf.mangayomi.local_directory_bookmarks"
  private var localDirectoryPickerResult: FlutterResult?
  private weak var localDirectoryPickerController: UIDocumentPickerViewController?
  private var activeSecurityScopedUrls: [String: URL] = [:]
  // The reader's volume-button page turns (VolumeKeys on the Dart side).
  // iOS cannot take the buttons, so the volume is watched and set back to
  // half after each press; it is given back as it was when they are let go.
  private var volumeKeysChannel: FlutterMethodChannel?
  private var volumeObservation: NSKeyValueObservation?
  private var volumeView: MPVolumeView?
  private var volumeBeforeReading: Float = 0.5
  /// The volume this app is setting, so the change it causes is not taken
  /// for a button press.
  private var volumeTarget: Float?
  // What owns the audio session (see applyAudioSession): read-aloud, a video,
  // the volume buttons, and the session as it was before any of them.
  private var spokenAudioOn = false
  private var videoOn = false
  private var volumeKeysOn = false
  private var sessionBefore: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
  private let audioSessionQueue = DispatchQueue(label: "com.kodjodevf.mangayomi.audio_session")
  // The screen's brightness before a reader set its own, given back on
  // "reset".
  private var brightnessBeforeReading: CGFloat?
  // The phone's physical orientation, for the video player (PhoneOrientation
  // in Dart). iOS reports it even when rotation lock is on; the player
  // combines it with what it knows about the lock.
  private var deviceOrientationChannel: FlutterMethodChannel?
  private var orientationObservers: [NSObjectProtocol] = []
  // Now Playing info on the lock screen, in Control Center and on headphones,
  // and their buttons (NowPlaying in Dart); also interruptions (a call, Siri)
  // and lost routes (headphones unplugged) that should pause playback.
  private var nowPlayingChannel: FlutterMethodChannel?
  private var nowPlayingTargets: [(MPRemoteCommand, Any)] = []
  private var nowPlayingCommandsKey = ""
  private var nowPlayingArtworkKey: String?
  private var nowPlayingArtwork: MPMediaItemArtwork?
  private var audioSessionObservers: [NSObjectProtocol] = []
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    nativeLog.notice("[Signing] \(Bundle.main.bundleIdentifier ?? "", privacy: .public) signed as \(Signing.signedAsOtherApp ?? "itself", privacy: .public)")
    let messenger = engineBridge.applicationRegistrar.messenger()

    let torrentQueue = DispatchQueue(label: "com.kodjodevf.mangayomi.libmtorrentserver", qos: .userInitiated)
    let mChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.libmtorrentserver",
      binaryMessenger: messenger
    )
    mChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "start":
        let args = call.arguments as? Dictionary<String, Any>
        let config = args?["config"] as? String
        // Start opens sockets and a database and resolves DNS: off the main
        // thread, one call at a time.
        torrentQueue.async {
          var error: NSError?
          var port = 0
          let started = LibmtorrentserverStart(config, &port, &error)
          let message = error?.localizedDescription ?? "start failed"
          DispatchQueue.main.async {
            if started {
              result(port)
            } else {
              result(FlutterError(code: "ERROR", message: message, details: nil))
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    let backgroundTaskChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.background_task",
      binaryMessenger: messenger
    )
    backgroundTaskChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "begin":
        let args = call.arguments as? Dictionary<String, Any>
        let name = args?["name"] as? String ?? "Mangayomi background task"
        let identifier = UUID().uuidString
        var task: UIBackgroundTaskIdentifier = .invalid
        task = UIApplication.shared.beginBackgroundTask(withName: name) {
          if task != .invalid {
            UIApplication.shared.endBackgroundTask(task)
          }
          self?.activeBackgroundTasks.removeValue(forKey: identifier)
        }
        if task == .invalid {
          result(nil)
        } else {
          self?.activeBackgroundTasks[identifier] = task
          result(identifier)
        }
      case "end":
        let args = call.arguments as? Dictionary<String, Any>
        guard let identifier = args?["identifier"] as? String,
              let task = self?.activeBackgroundTasks.removeValue(forKey: identifier) else {
          result(nil)
          return
        }
        UIApplication.shared.endBackgroundTask(task)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    let volumeChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.volume_keys",
      binaryMessenger: messenger
    )
    volumeKeysChannel = volumeChannel
    volumeChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "enable":
        self?.enableVolumeKeys()
        result(nil)
      case "disable":
        self?.disableVolumeKeys()
        result(nil)
      case "showVolume":
        // The player's, left by package:volume_controller; not the reader's.
        self?.keyWindow()?.subviews
          .filter { $0 is MPVolumeView && $0 !== self?.volumeView }
          .forEach { $0.removeFromSuperview() }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    let brightnessChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.screen_brightness",
      binaryMessenger: messenger
    )
    brightnessChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      guard let self else { return result(nil) }
      switch call.method {
      case "set":
        if let value = call.arguments as? Double {
          if self.brightnessBeforeReading == nil {
            self.brightnessBeforeReading = UIScreen.main.brightness
          }
          UIScreen.main.brightness = CGFloat(min(max(value, 0.01), 1))
        }
        result(nil)
      case "get":
        result(Double(UIScreen.main.brightness))
      case "reset":
        if let before = self.brightnessBeforeReading {
          UIScreen.main.brightness = before
          self.brightnessBeforeReading = nil
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    let orientationChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.device_orientation",
      binaryMessenger: messenger
    )
    deviceOrientationChannel = orientationChannel
    orientationChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "start":
        self?.startOrientationReports()
        result(nil)
      case "held":
        result(self?.heldOrientation())
      case "stop":
        self?.stopOrientationReports()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

    let nowPlaying = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.now_playing",
      binaryMessenger: messenger
    )
    nowPlayingChannel = nowPlaying
    nowPlaying.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "update":
        self?.updateNowPlaying(call.arguments as? [String: Any] ?? [:])
        result(nil)
      case "clear":
        self?.clearNowPlaying()
        result(nil)
      case "video":
        self?.videoOn = call.arguments as? Bool ?? false
        self?.applyAudioSession()
        result(nil)
      case "spokenAudio":
        self?.spokenAudioOn = call.arguments as? Bool ?? false
        // A word's recording, at its end, would close the session under the
        // voice.
        if self?.spokenAudioOn == true { Lookup.stop() }
        self?.applyAudioSession()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    observeAudioSession()

    // Saves a reader page to Photos, asking for add-only access.
    let photos = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.photos",
      binaryMessenger: messenger
    )
    photos.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard call.method == "save", let bytes = call.arguments as? FlutterStandardTypedData else {
        result(FlutterMethodNotImplemented)
        return
      }
      PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
        guard status == .authorized || status == .limited else {
          DispatchQueue.main.async { result("denied") }
          return
        }
        PHPhotoLibrary.shared().performChanges({
          PHAssetCreationRequest.forAsset().addResource(with: .photo, data: bytes.data, options: nil)
        }) { ok, error in
          if let error { nativeLog.error("[photos] save failed: \(error.localizedDescription, privacy: .public)") }
          DispatchQueue.main.async { result(ok ? "saved" : "failed") }
        }
      }
    })

    let openedFiles = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.opened_files",
      binaryMessenger: messenger
    )
    openedFiles.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "take" {
        result(OpenedFiles.pending)
        OpenedFiles.pending.removeAll()
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
    OpenedFiles.channel = openedFiles

    // The menu of the app's icon on the home screen: Dart names its item in the
    // app's language, and it comes back as a link (SceneDelegate).
    let iconMenu = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.icon_menu",
      binaryMessenger: messenger
    )
    iconMenu.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard call.method == "offer",
            let args = call.arguments as? [String: String],
            let title = args["title"], let link = args["link"] else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.shortcutItems = [
        UIApplicationShortcutItem(
          type: link, localizedTitle: title, localizedSubtitle: nil,
          icon: UIApplicationShortcutIcon(systemImageName: "play.fill"), userInfo: nil
        )
      ]
      result(nil)
    })

    // The book reader's lookup card: Apple's dictionary, on-device translation
    // (iOS 18+) or the translation sheet (iOS 17.4), the word's recording, and
    // the on-device model's meaning in the sentence (iOS 26).
    let lookup = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.lookup",
      binaryMessenger: messenger
    )
    lookup.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      switch call.method {
      case "hasDefinition":
        guard let term = call.arguments as? String else { return result(false) }
        Lookup.hasDefinition(term, result: result)
      case "canDefine":
        result(Lookup.canDefine)
      case "definitions":
        guard let term = call.arguments as? String else { return result(nil) }
        Lookup.definitions(term, result: result)
      case "showDefinition":
        // Where the card can't show the entries: Apple's view, half the
        // screen high so the page stays in sight, pulled up for more.
        guard let term = call.arguments as? String, let top = Lookup.top() else { return result(nil) }
        let controller = UIReferenceLibraryViewController(term: term)
        controller.modalPresentationStyle = .pageSheet
        if let sheet = controller.sheetPresentationController {
          sheet.detents = [.medium(), .large()]
          sheet.prefersGrabberVisible = true
        }
        top.present(controller, animated: true)
        result(nil)
      case "excludeFromBackup":
        // What can be downloaded again, so iCloud and device backups skip it.
        guard let path = call.arguments as? String else { return result(false) }
        var url = URL(fileURLWithPath: path)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        result((try? url.setResourceValues(values)) != nil)
      case "readings":
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String else { return result(nil) }
        result(Lookup.reading(text, lang: args["lang"] as? String ?? ""))
      case "script":
        // Chinese in simplified (Hans) or traditional (Hant) characters.
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String else { return result(nil) }
        let transform = args["to"] as? String == "Hant" ? "Hans-Hant" : "Hant-Hans"
        result(text.applyingTransform(StringTransform(rawValue: transform), reverse: false))
      case "wordAt":
        // The word around a place in a text without spaces, counted as Dart does.
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String,
              let at = args["at"] as? Int, at >= 0, at < text.utf16.count else { return result(nil) }
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text
        result(String(text[tokenizer.tokenRange(at: String.Index(utf16Offset: at, in: text))]))
      case "translate":
        guard #available(iOS 18.0, *),
              let args = call.arguments as? [String: Any],
              let text = args["text"] as? String,
              let target = args["target"] as? String else { return result(["status": "unsupported"]) }
        Lookup.translate(
          text: text,
          lang: args["lang"] as? String ?? "",
          target: target,
          result: result
        )
      case "download":
        guard #available(iOS 18.0, *),
              let args = call.arguments as? [String: Any],
              let source = args["source"] as? String,
              let target = args["target"] as? String else { return result(false) }
        Lookup.download(
          source: source,
          target: target,
          title: args["title"] as? String ?? "",
          result: result
        )
      case "languages":
        guard #available(iOS 18.0, *) else { return result([]) }
        Lookup.languages(source: call.arguments as? String ?? "", result: result)
      case "showTranslation":
        guard #available(iOS 17.4, *), let text = call.arguments as? String else { return result(nil) }
        Lookup.showTranslation(text: text)
        result(nil)
      case "play":
        guard let url = (call.arguments as? String).flatMap(URL.init(string:)) else { return result(false) }
        Lookup.play(url, result: result)
      case "explain":
        guard let args = call.arguments as? [String: Any],
              let word = args["word"] as? String,
              let sentence = args["sentence"] as? String else { return result(nil) }
        Lookup.explain(
          word: word,
          sentence: sentence,
          target: args["target"] as? String ?? "",
          lang: args["lang"] as? String ?? "",
          result: result
        )
      case "log":
        nativeLog.notice("\(call.arguments as? String ?? "", privacy: .public)")
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })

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

  private func enableVolumeKeys() {
    guard volumeObservation == nil else { return }
    let session = AVAudioSession.sharedInstance()
    // outputVolume only reports changes while the session is active.
    volumeKeysOn = true
    applyAudioSession()
    volumeBeforeReading = session.outputVolume

    // Off screen and nearly transparent: present, so the system shows no
    // volume panel, and its slider is how the volume is set back.
    let view = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))
    view.alpha = 0.01
    keyWindow()?.addSubview(view)
    volumeView = view

    // Half, so a press either way changes it.
    setSystemVolume(0.5)
    volumeObservation = session.observe(\.outputVolume, options: [.old, .new]) {
      [weak self] _, change in
      guard let new = change.newValue, let old = change.oldValue, new != old else { return }
      DispatchQueue.main.async {
        guard let self, self.volumeObservation != nil else { return }
        // Ignore the change this app made. Any other change is a press, however
        // soon after the last one: a time window missed quick presses and left the
        // volume changed.
        if let target = self.volumeTarget, abs(new - target) < 0.01 {
          self.volumeTarget = nil
          return
        }
        self.volumeKeysChannel?.invokeMethod("press", arguments: new > old ? "up" : "down")
        self.setSystemVolume(0.5)
      }
    }
  }

  private func disableVolumeKeys() {
    guard volumeObservation != nil else { return }
    volumeObservation?.invalidate()
    volumeObservation = nil
    setSystemVolume(volumeBeforeReading)
    volumeKeysOn = false
    applyAudioSession()
    // Let the slider apply the volume before removing the view. Capture this
    // view: enabling again in the meantime creates a new one.
    let old = volumeView
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
      old?.removeFromSuperview()
      if self?.volumeView === old { self?.volumeView = nil }
    }
  }

  /// Sets the system volume through the hidden volume view's slider; the
  /// change it causes is not taken for a press.
  private func setSystemVolume(_ value: Float) {
    guard let slider = volumeView?.subviews.compactMap({ $0 as? UISlider }).first else { return }
    volumeTarget = value
    DispatchQueue.main.async {
      slider.value = value
    }
  }

  private func startOrientationReports() {
    if orientationObservers.isEmpty {
      UIDevice.current.beginGeneratingDeviceOrientationNotifications()
      orientationObservers = [
        UIDevice.orientationDidChangeNotification, UIApplication.didBecomeActiveNotification,
      ].map { name in
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) {
          [weak self] _ in self?.reportOrientation()
        }
      }
    }
    reportOrientation()
  }

  private func reportOrientation() {
    guard let held = heldOrientation() else { return }
    deviceOrientationChannel?.invokeMethod("held", arguments: held)
  }

  private func heldOrientation() -> String? {
    switch UIDevice.current.orientation {
    case .portrait: return "portrait"
    case .landscapeLeft, .landscapeRight: return "landscape"
    default: return nil  // face up or down, upside down, unknown
    }
  }

  private func stopOrientationReports() {
    guard !orientationObservers.isEmpty else { return }
    orientationObservers.forEach { NotificationCenter.default.removeObserver($0) }
    orientationObservers = []
    UIDevice.current.endGeneratingDeviceOrientationNotifications()
  }

  /// Configures the audio session for whatever owns the audio. Read-aloud
  /// uses spoken audio, which keeps playing when the phone is locked, another
  /// app is open or the ring switch is on silent, and pauses other apps'
  /// audio. So does a video, from when its sound starts: mpv only makes the
  /// session active. Neither may mix with other apps, or iOS shows no
  /// controls for it on the lock screen. Otherwise the volume buttons use an
  /// active ambient session that does mix, so presses are detected without
  /// cutting other apps' audio. With none of them the audio goes back to the
  /// other apps.
  fileprivate func applyAudioSession() {
    let session = AVAudioSession.sharedInstance()
    guard spokenAudioOn || videoOn || volumeKeysOn else {
      guard let (category, mode, options) = sessionBefore else { return }
      sessionBefore = nil
      // Off the main thread, as it waits for the sound to stop.
      audioSessionQueue.async {
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
        try? session.setCategory(category, mode: mode, options: options)
      }
      return
    }
    audioSessionQueue.sync {
      if sessionBefore == nil {
        sessionBefore = (session.category, session.mode, session.categoryOptions)
      }
      if spokenAudioOn {
        try? session.setCategory(.playback, mode: .spokenAudio, options: [])
      } else if videoOn {
        try? session.setCategory(.playback, mode: .moviePlayback, options: [])
        return
      } else {
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
      }
      try? session.setActive(true)
    }
  }

  private func updateNowPlaying(_ args: [String: Any]) {
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: args["title"] as? String ?? "",
      MPNowPlayingInfoPropertyElapsedPlaybackTime: args["position"] as? Double ?? 0,
      MPNowPlayingInfoPropertyPlaybackRate: args["rate"] as? Double ?? 0,
      MPNowPlayingInfoPropertyMediaType: (args["video"] as? Bool ?? false)
        ? MPNowPlayingInfoMediaType.video.rawValue
        : MPNowPlayingInfoMediaType.audio.rawValue,
    ]
    if let artist = args["artist"] as? String {
      info[MPMediaItemPropertyArtist] = artist
    }
    // No duration: a live stream, or speech, which has no timeline.
    if let duration = args["duration"] as? Double, duration > 0 {
      info[MPMediaItemPropertyPlaybackDuration] = duration
    }
    // The artwork is sent and decoded once per key.
    let key = args["artworkKey"] as? String
    if key != nowPlayingArtworkKey {
      nowPlayingArtworkKey = key
      nowPlayingArtwork = nil
      if let data = (args["artwork"] as? FlutterStandardTypedData)?.data,
         let image = UIImage(data: data) {
        nowPlayingArtwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
      }
    }
    if let artwork = nowPlayingArtwork {
      info[MPMediaItemPropertyArtwork] = artwork
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    setNowPlayingCommands(
      args["commands"] as? [String] ?? [],
      skip: args["skip"] as? Double ?? 10
    )
  }

  private func clearNowPlaying() {
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    nowPlayingArtworkKey = nil
    nowPlayingArtwork = nil
    setNowPlayingCommands([], skip: 10)
  }

  /// Enables only the named commands: the lock screen shows skip buttons when
  /// they are enabled, and headphones send next and previous.
  private func setNowPlayingCommands(_ names: [String], skip: Double) {
    let key = names.joined(separator: ",") + "|\(skip)"
    guard key != nowPlayingCommandsKey else { return }
    nowPlayingCommandsKey = key
    let center = MPRemoteCommandCenter.shared()
    for (command, target) in nowPlayingTargets {
      command.removeTarget(target)
    }
    nowPlayingTargets.removeAll()
    for command in [
      center.playCommand, center.pauseCommand, center.togglePlayPauseCommand,
      center.skipForwardCommand, center.skipBackwardCommand,
      center.changePlaybackPositionCommand, center.nextTrackCommand,
      center.previousTrackCommand,
    ] {
      command.isEnabled = false
    }
    func on(_ command: MPRemoteCommand, _ name: String, _ value: ((MPRemoteCommandEvent) -> Double?)? = nil) {
      command.isEnabled = true
      let target = command.addTarget { [weak self] event in
        let argument: Any = value?(event) ?? NSNull()
        self?.nowPlayingChannel?.invokeMethod("command", arguments: ["name": name, "value": argument])
        return .success
      }
      nowPlayingTargets.append((command, target))
    }
    if names.contains("play") { on(center.playCommand, "play") }
    if names.contains("pause") { on(center.pauseCommand, "pause") }
    if names.contains("toggle") { on(center.togglePlayPauseCommand, "toggle") }
    if names.contains("skip") {
      center.skipForwardCommand.preferredIntervals = [NSNumber(value: skip)]
      center.skipBackwardCommand.preferredIntervals = [NSNumber(value: skip)]
      on(center.skipForwardCommand, "skipForward") { ($0 as? MPSkipIntervalCommandEvent)?.interval }
      on(center.skipBackwardCommand, "skipBackward") { ($0 as? MPSkipIntervalCommandEvent)?.interval }
    }
    if names.contains("seek") {
      on(center.changePlaybackPositionCommand, "seek") {
        ($0 as? MPChangePlaybackPositionCommandEvent)?.positionTime
      }
    }
    if names.contains("next") { on(center.nextTrackCommand, "next") }
    if names.contains("previous") { on(center.previousTrackCommand, "previous") }
  }

  /// Observes interruptions and route changes. A call or Siri interrupts
  /// playback ("interrupted") and gives it back, with iOS saying whether to
  /// resume ("resume"); unplugged headphones or speakers ("routeLost") pause
  /// it, as iOS players do.
  private func observeAudioSession() {
    let center = NotificationCenter.default
    audioSessionObservers.append(center.addObserver(
      forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
    ) { [weak self] note in
      guard let info = note.userInfo,
            let raw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
            let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
      let name: String
      if type == .began {
        // Not a real interruption: iOS only suspended the app.
        if let reason = info[AVAudioSessionInterruptionReasonKey] as? UInt,
           AVAudioSession.InterruptionReason(rawValue: reason) == .appWasSuspended {
          return
        }
        name = "interrupted"
      } else {
        let options = AVAudioSession.InterruptionOptions(
          rawValue: info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
        name = options.contains(.shouldResume) ? "resume" : "interruptionEnded"
      }
      self?.nowPlayingChannel?.invokeMethod("command", arguments: ["name": name, "value": NSNull()])
    })
    audioSessionObservers.append(center.addObserver(
      forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main
    ) { [weak self] note in
      guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
            AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable
      else { return }
      self?.nowPlayingChannel?.invokeMethod("command", arguments: ["name": "routeLost", "value": NSNull()])
    })
  }

  private func keyWindow() -> UIWindow? {
    return UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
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
    var presenter = keyWindow()?.rootViewController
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
      // A folder opened through its bookmark may spell its path otherwise
      // than the caller, who matches entries against its own spelling; a
      // folder moved in Files lists where it now is.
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

  /// Where a saved bookmark now places the folder at [path], which is not
  /// where [path] says when the folder was renamed or moved in Files; nil
  /// when no bookmark covers [path] or it no longer resolves.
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
    let saved = UserDefaults.standard.dictionary(forKey: localDirectoryBookmarksKey) as? [String: Data] ?? [:]
    // Keys saved by older versions may keep /private.
    return Dictionary(saved.map { (Self.canonicalPath($0.key), $0.value) }) { first, _ in first }
  }

  /// [error] as "domain code: description", for the log.
  private static func describe(_ error: Error) -> String {
    let e = error as NSError
    return "\(e.domain) \(e.code): \(e.localizedDescription)"
  }

  /// [path] spelled one way whether or not it can be reached now.
  /// standardizedFileURL drops a leading /private only when the path without
  /// it can be seen, which a folder outside the app can't until its bookmark
  /// is opened, so a key saved at the pick would be missed after a restart.
  private static func canonicalPath(_ path: String) -> String {
    let standard = URL(fileURLWithPath: path).standardized.path
    return standard.hasPrefix("/private/") ? String(standard.dropFirst("/private".count)) : standard
  }
}

// Deep links: app_links picks up scene links itself through FlutterSceneDelegate.

/// Apple's dictionary, readings and translation for the book reader's
/// lookup card. Before iOS 26 the Translation framework only works from
/// SwiftUI, so an invisible view hosts it while it translates; its download
/// prompt needs a visible one ([download]).
enum Lookup {
  static func top() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  /// The terms Apple's dictionary has (main thread only). A "no" isn't
  /// kept: a dictionary downloaded since may have the word.
  private static var defined: Set<String> = []
  /// The calls waiting on a check under way, by term (main thread only).
  private static var checking: [String: [FlutterResult]] = [:]

  /// Whether Apple's dictionary has [term]. The check can take seconds (it
  /// loads the dictionaries) and froze the app on the main thread, so it runs
  /// on a background queue, once for the calls that ask meanwhile.
  static func hasDefinition(_ term: String, result: @escaping FlutterResult) {
    if defined.contains(term) { return result(true) }
    if checking[term] != nil {
      checking[term]?.append(result)
      return
    }
    checking[term] = [result]
    DispatchQueue.global(qos: .userInitiated).async {
      let has = UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm: term)
      DispatchQueue.main.async {
        if has { defined.insert(term) }
        for waiting in checking.removeValue(forKey: term) ?? [] { waiting(has) }
      }
    }
  }

  // The dictionaries' entries in the card. UIKit's dictionary view reads them
  // through a private class, the same from iOS 10 to 26.1 (class dumps in the
  // research ledger, r0419-r0427); each piece is looked up by name and used
  // only if it is there, so a change in iOS shows Apple's view instead.
  private static let managerClass: AnyClass? = NSClassFromString("_UIDictionaryManager")
  private static let makeManager = NSSelectorFromString("assetManager")
  private static let valuesForTerm = NSSelectorFromString("_definitionValuesForTerm:")
  private typealias MakeManager = @convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?

  /// Whether this iOS lets the card show the dictionaries' entries.
  static var canDefine: Bool {
    guard let type = managerClass else { return false }
    return class_getClassMethod(type, makeManager) != nil
      && class_getInstanceMethod(type, valuesForTerm) != nil
  }

  /// Made once, off the main thread: making it loads the dictionaries.
  private static var manager: NSObject?
  private static let dictionaryQueue = DispatchQueue(
    label: "com.kodjodevf.mangayomi.lookup.dictionary", qos: .userInitiated
  )

  /// The entries the dictionaries turned on in Settings have for [term], one
  /// per dictionary: its `name` and its text as `runs` of one style each; nil
  /// when this iOS has no way in.
  static func definitions(_ term: String, result: @escaping FlutterResult) {
    guard canDefine, let type = managerClass else { return result(nil) }
    let started = Date()
    dictionaryQueue.async {
      if manager == nil, let method = class_getClassMethod(type, makeManager) {
        let make = unsafeBitCast(method_getImplementation(method), to: MakeManager.self)
        manager = make(type, makeManager)?.takeUnretainedValue() as? NSObject
      }
      let current = manager
      // The entries' text is made from HTML, which belongs on the main thread,
      // as in Apple's own view.
      DispatchQueue.main.async {
        guard let current, current.responds(to: valuesForTerm) else {
          nativeLog.notice("[lookup] definitions: the dictionaries can't be read")
          return result(nil)
        }
        let values = current.perform(valuesForTerm, with: term)?.takeUnretainedValue() as? [NSObject] ?? []
        let entries: [[String: Any]] = values.compactMap { value in
          guard let text = property(value, "definition") as? NSAttributedString, text.length > 0 else {
            return nil
          }
          return [
            "name": property(value, "localizedDictionaryName") as? String ?? "",
            "runs": runs(of: text),
          ]
        }
        let ms = Int(Date().timeIntervalSince(started) * 1000)
        nativeLog.notice("[lookup] definitions: \(entries.count, privacy: .public) in \(ms, privacy: .public) ms")
        result(entries)
      }
    }
  }

  /// [object]'s property [name], when it has one.
  private static func property(_ object: NSObject, _ name: String) -> Any? {
    object.responds(to: NSSelectorFromString(name)) ? object.value(forKey: name) : nil
  }

  /// [text] as runs of one style each: `t` the text, `b` bold, `i` italic,
  /// `s` its size against the body's, the size most of the text is in.
  static func runs(of text: NSAttributedString) -> [[String: Any]] {
    let all = NSRange(location: 0, length: text.length)
    var sizes: [CGFloat: Int] = [:]
    text.enumerateAttribute(.font, in: all) { value, range, _ in
      if let font = value as? UIFont { sizes[font.pointSize, default: 0] += range.length }
    }
    let body = sizes.max { $0.value < $1.value }?.key ?? UIFont.systemFontSize
    let string = text.string as NSString
    var out: [[String: Any]] = []
    text.enumerateAttribute(.font, in: all) { value, range, _ in
      var run: [String: Any] = ["t": string.substring(with: range)]
      if let font = value as? UIFont {
        let traits = font.fontDescriptor.symbolicTraits
        if traits.contains(.traitBold) { run["b"] = true }
        if traits.contains(.traitItalic) { run["i"] = true }
        if abs(font.pointSize - body) > 0.5 { run["s"] = Double(font.pointSize / body) }
      }
      out.append(run)
    }
    return out
  }

  /// Adds [view] behind the front screen, out of sight. Returns, and passes
  /// to the view, a closure that removes it; nil when there is no screen.
  @discardableResult
  static func host<V: View>(_ view: (@escaping () -> Void) -> V) -> (() -> Void)? {
    guard let top = top() else { return nil }
    var hosting: UIViewController?
    let remove = {
      DispatchQueue.main.async {
        hosting?.willMove(toParent: nil)
        hosting?.view.removeFromSuperview()
        hosting?.removeFromParent()
        hosting = nil
      }
    }
    let controller = UIHostingController(rootView: view(remove))
    hosting = controller
    controller.view.backgroundColor = .clear
    controller.view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
    controller.view.alpha = 0.011
    top.addChild(controller)
    top.view.addSubview(controller.view)
    controller.didMove(toParent: top)
    return remove
  }

  /// The reading of [text]: pinyin for Chinese, hiragana for Japanese; nil
  /// when it has no Chinese characters.
  static func reading(_ text: String, lang: String) -> String? {
    let han = text.unicodeScalars.contains {
      (0x3400...0x9FFF).contains($0.value) || (0xF900...0xFAFF).contains($0.value)
        || (0x20000...0x2FA1F).contains($0.value)
    }
    guard han else { return nil }
    let kana = text.unicodeScalars.contains { (0x3040...0x30FF).contains($0.value) }
    if lang.lowercased().hasPrefix("ja") || kana {
      // The tokenizer's romaji converted back to kana. A reading dictionary
      // would do better if its guesses at names fall short.
      let string = text as NSString
      let tokenizer = CFStringTokenizerCreate(
        nil, text as CFString, CFRange(location: 0, length: string.length),
        kCFStringTokenizerUnitWordBoundary, Locale(identifier: "ja") as CFLocale
      )
      var out = ""
      while CFStringTokenizerAdvanceToNextToken(tokenizer).rawValue != 0 {
        let range = CFStringTokenizerGetCurrentTokenRange(tokenizer)
        let token = string.substring(with: NSRange(location: range.location, length: range.length))
        if let latin = CFStringTokenizerCopyCurrentTokenAttribute(
             tokenizer, kCFStringTokenizerAttributeLatinTranscription) as? String,
           let hiragana = latin.applyingTransform(.latinToHiragana, reverse: false) {
          out += hiragana
        } else {
          out += token
        }
      }
      return out.isEmpty || out == text ? nil : out
    }
    return text.applyingTransform(.mandarinToLatin, reverse: false)
  }

  /// Detects the language of [text] with NaturalLanguage, using the book's
  /// language [hint] for words too short to tell.
  static func detect(_ text: String, hint: String) -> String? {
    let recognizer = NLLanguageRecognizer()
    let tag = hint.lowercased().replacingOccurrences(of: "_", with: "-")
    if tag.hasPrefix("zh") {
      let traditional = ["hant", "tw", "hk", "mo"].contains { tag.contains($0) }
      let chinese: NLLanguage = traditional ? .traditionalChinese : .simplifiedChinese
      recognizer.languageHints = [chinese: 0.9]
    } else if let base = tag.split(separator: "-").first {
      recognizer.languageHints = [NLLanguage(rawValue: String(base)): 0.9]
    }
    recognizer.processString(text)
    if let language = recognizer.dominantLanguage, language != .undetermined {
      return language.rawValue
    }
    return hint.isEmpty ? nil : hint
  }

  /// A language code in the form Dart uses: `en`, `zh-Hans`.
  @available(iOS 16.0, *)
  static func code(of language: Locale.Language) -> String {
    let full = Locale.Language(identifier: language.maximalIdentifier)
    let base = full.languageCode?.identifier ?? language.minimalIdentifier
    if base == "zh", let script = full.script?.identifier { return "zh-\(script)" }
    return base
  }

  /// Translates [text] on the device. Answers a map with `text`, or a
  /// `status` of download (the language pair isn't downloaded), unsupported,
  /// same (already in that language), unknown or error, plus the `source`
  /// language detected. Never prompts to download; that is [download]'s job.
  @available(iOS 18.0, *)
  static func translate(text: String, lang: String, target: String, result: @escaping FlutterResult) {
    let once = Once(result)
    let started = Date()
    // Every outcome goes to the device log, which can be read over USB; the
    // first one is the answer (main thread only).
    var answered = false
    let answer: ([String: Any]) -> Void = { value in
      guard !answered else { return }
      answered = true
      let ms = Int(Date().timeIntervalSince(started) * 1000)
      let status = value["status"] as? String ?? "done"
      let source = value["source"] as? String ?? "?"
      let message = value["message"] as? String ?? ""
      nativeLog.notice(
        "[lookup] translate \(status, privacy: .public) from \(source, privacy: .public) in \(ms, privacy: .public) ms \(message, privacy: .public)"
      )
      once(value)
    }
    Task { @MainActor in
      guard let source = detect(text, hint: lang) else { return answer(["status": "unknown"]) }
      let from = Locale.Language(identifier: source)
      let to = Locale.Language(identifier: target)
      if code(of: from) == code(of: to) {
        return answer(["status": "same", "source": source])
      }
      switch await LanguageAvailability().status(from: from, to: to) {
      case .installed: break
      case .supported: return answer(["status": "download", "source": source])
      default: return answer(["status": "unsupported", "source": source])
      }
      let done: (String?, String?) -> Void = { translated, failure in
        if let translated {
          answer(["text": translated, "source": source])
        } else {
          answer(["status": "error", "message": failure ?? "", "source": source])
        }
      }
      // From when the session starts: a translation that never answers shows
      // an error instead of a spinner.
      DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
        answer(["status": "error", "message": "no answer in 20 s", "source": source])
      }
      if #available(iOS 26.0, *) {
        do {
          let session = TranslationSession(installedSource: from, target: to)
          done(try await session.translate(text).targetText, nil)
        } catch {
          let e = error as NSError
          done(nil, "\(e.domain) \(e.code): \(e.localizedDescription)")
        }
        return
      }
      // Before iOS 26 a session is only available from SwiftUI. The languages are
      // downloaded, so it shows no prompt.
      let hide = host { remove in
        TranslateTask(configuration: .init(source: from, target: to), text: text) { translated, failure in
          done(translated, failure)
          remove()
        }
      }
      guard let hide else { return done(nil, "no screen to translate from") }
      DispatchQueue.main.asyncAfter(deadline: .now() + 20) { hide() }
    }
  }

  /// Asks to download the [source]-[target] language pair, over a sheet the
  /// reader sees, and waits for it; true once it is downloaded.
  @available(iOS 18.0, *)
  static func download(source: String, target: String, title: String, result: @escaping FlutterResult) {
    guard let top = top() else { return result(false) }
    let answer = Once(result)
    weak var controller: UIViewController?
    let sheet = DownloadSheet(
      source: Locale.Language(identifier: source),
      target: Locale.Language(identifier: target),
      title: title
    ) { ready in
      answer(ready)
      DispatchQueue.main.async { controller?.dismiss(animated: true) }
    }
    let hosting = UIHostingController(rootView: sheet)
    hosting.sheetPresentationController?.detents = [.medium()]
    controller = hosting
    top.present(hosting, animated: true)
  }

  /// The languages Apple can translate into, each by its own name, with
  /// `installed` when the pair from [source] is downloaded.
  @available(iOS 18.0, *)
  static func languages(source: String, result: @escaping FlutterResult) {
    Task { @MainActor in
      let availability = LanguageAvailability()
      let from = source.isEmpty ? nil : Locale.Language(identifier: source)
      var seen = Set<String>()
      var out: [[String: Any]] = []
      for language in await availability.supportedLanguages {
        let id = code(of: language)
        guard seen.insert(id).inserted else { continue }
        var installed = false
        if let from, id != code(of: from) {
          installed = await availability.status(from: from, to: language) == .installed
        }
        out.append([
          "code": id,
          "name": Locale(identifier: id).localizedString(forIdentifier: id) ?? id,
          "installed": installed,
        ])
      }
      result(out)
    }
  }

  @available(iOS 17.4, *)
  static func showTranslation(text: String) {
    host { remove in TranslateSheet(text: text, dismissed: remove) }
  }

  private static var player: AVPlayer?
  private static var status: NSKeyValueObservation?
  private static var ended: NSObjectProtocol?
  private static var sessionBefore: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
  /// The call still waiting for its recording to start.
  private static var pending: Once?

  /// Plays the recording at [url] as spoken audio, which the ring switch
  /// doesn't silence; answers true once it plays, false when it can't load
  /// within 3 seconds, so the device voice can say the word instead.
  static func play(_ url: URL, result: @escaping FlutterResult) {
    stop()
    let answer = Once(result)
    pending = answer
    let item = AVPlayerItem(url: url)
    let current = AVPlayer(playerItem: item)
    player = current
    status = item.observe(\.status, options: [.initial, .new]) { item, _ in
      DispatchQueue.main.async {
        guard player === current else { return }
        switch item.status {
        case .readyToPlay:
          let session = AVAudioSession.sharedInstance()
          if sessionBefore == nil {
            sessionBefore = (session.category, session.mode, session.categoryOptions)
          }
          try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
          try? session.setActive(true)
          current.play()
          answer(true)
        case .failed:
          stopPlaying()
          answer(false)
        default:
          break
        }
      }
    }
    ended = NotificationCenter.default.addObserver(
      forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
    ) { _ in
      if player === current { stopPlaying() }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
      if player === current, item.status != .readyToPlay {
        stopPlaying()
        answer(false)
      }
    }
  }

  /// Stops a recording for what comes after it. One still loading counts as
  /// played, or the device's voice would say the word over that.
  static func stop() {
    pending?(true)
    pending = nil
    stopPlaying()
  }

  /// Stops the recording and gives the audio session back as it was.
  private static func stopPlaying() {
    player?.pause()
    player = nil
    status = nil
    if let observer = ended { NotificationCenter.default.removeObserver(observer) }
    ended = nil
    if let (category, mode, options) = sessionBefore {
      let session = AVAudioSession.sharedInstance()
      // Ducked apps get their volume back only when the session ends.
      try? session.setActive(false, options: .notifyOthersOnDeactivation)
      try? session.setCategory(category, mode: mode, options: options)
      sessionBefore = nil
      // Turning pages with the volume buttons, or reading aloud, needs it
      // active again.
      (UIApplication.shared.delegate as? AppDelegate)?.applyAudioSession()
    }
  }

  /// What [word] means in [sentence], in a few words of the [target]
  /// language, from Apple's on-device model (iOS 26 with Apple Intelligence
  /// on); nil where it isn't available or fails.
  static func explain(word: String, sentence: String, target: String, lang: String, result: @escaping FlutterResult) {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      let answer = Once(result)
      // A model that doesn't answer in time leaves the line out.
      DispatchQueue.main.asyncAfter(deadline: .now() + 15) { answer(nil) }
      Task { @MainActor in
        let availability = SystemLanguageModel.default.availability
        guard case .available = availability else {
          nativeLog.notice("[lookup] explain unavailable: \(String(describing: availability), privacy: .public)")
          return answer(nil)
        }
        let english = Locale(identifier: "en")
        let language = english.localizedString(forIdentifier: target) ?? target
        let book = lang.isEmpty ? "a book" : "a book in \(english.localizedString(forIdentifier: lang) ?? lang)"
        let instructions = "You help someone reading \(book). Given a sentence and one word or phrase from it, "
          + "answer with what that word means in that sentence, in \(language), in a few words. "
          + "Answer with the meaning only: no explanation, no quotes, no other language."
        let session = LanguageModelSession(instructions: instructions)
        do {
          let reply = try await session.respond(
            to: "Sentence: \(sentence)\nWord: \(word)",
            options: GenerationOptions(temperature: 0.2, maximumResponseTokens: 40)
          )
          answer(reply.content)
        } catch {
          nativeLog.error("[lookup] explain failed: \(error.localizedDescription, privacy: .public)")
          answer(nil)
        }
      }
      return
    }
    #endif
    result(nil)
  }
}

/// Wraps a FlutterResult so it is answered only once; the first answer wins.
final class Once {
  private var result: FlutterResult?
  init(_ result: @escaping FlutterResult) { self.result = result }
  func callAsFunction(_ value: Any?) {
    DispatchQueue.main.async { [self] in
      result?(value)
      result = nil
    }
  }
}

@available(iOS 18.0, *)
private struct TranslateTask: View {
  let configuration: TranslationSession.Configuration
  let text: String
  let done: (String?, String?) -> Void

  var body: some View {
    Color.clear.translationTask(configuration) { session in
      do {
        done(try await session.translate(text).targetText, nil)
      } catch {
        nativeLog.error("[lookup] translate failed: \(error.localizedDescription, privacy: .public)")
        done(nil, error.localizedDescription)
      }
    }
  }
}

/// The sheet iOS shows its download prompt over; it stays until the
/// languages are downloaded or the reader closes it.
@available(iOS 18.0, *)
private struct DownloadSheet: View {
  let source: Locale.Language
  let target: Locale.Language
  let title: String
  let done: (Bool) -> Void

  var body: some View {
    VStack(spacing: 16) {
      ProgressView()
      Text(title).font(.headline).multilineTextAlignment(.center)
    }
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .translationTask(TranslationSession.Configuration(source: source, target: target)) { session in
      do {
        try await session.prepareTranslation()
        // This returns once the reader accepts; then wait for the download.
        let availability = LanguageAvailability()
        for _ in 0..<240 {
          if await availability.status(from: source, to: target) == .installed { return done(true) }
          try await Task.sleep(for: .milliseconds(500))
        }
        done(false)
      } catch {
        nativeLog.error("[lookup] download failed: \(error.localizedDescription, privacy: .public)")
        done(false)
      }
    }
    .onDisappear { done(false) }
  }
}

@available(iOS 17.4, *)
private struct TranslateSheet: View {
  let text: String
  let dismissed: () -> Void
  @State private var shown = false

  var body: some View {
    Color.clear
      .translationPresentation(isPresented: $shown, text: text)
      .onAppear { shown = true }
      .onChange(of: shown) { _, now in
        if !now { dismissed() }
      }
  }
}

/// Files opened in Mangayomi from Files or another app (an EPUB book, a CBZ
/// volume). iOS first copies each into Documents/Inbox
/// (LSSupportsOpeningDocumentsInPlace is NO): an original opened in place
/// reaches an install signed with another App ID only as a bookmark that
/// fileproviderd won't resolve, and UIKit drops it silently. Each file is
/// then copied into the app's temporary folder, off the main thread, for
/// Dart to move into the books folder; Dart asks for them ("take") when
/// notified and at startup. Dart hears about every file, its copy ("path")
/// or why it couldn't be read ("error"), so an open never fails silently.
enum OpenedFiles {
  static var channel: FlutterMethodChannel?
  static var pending: [[String: String]] = []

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

  /// Copies [url] into a folder of its own, so two files with the same name
  /// opened together both arrive. The read is coordinated, which downloads a
  /// file iCloud Drive keeps off the device, without asking apps that have it
  /// open to save first: Apple documents that request as failing for files
  /// opened from Files. If coordination is refused, the file is read as is.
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

/// The scene delegate: Flutter's, plus files opened in the app and the menu of
/// its icon, which no plugin handles; links (mangayomi://) still go to the
/// plugins.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    OpenedFiles.take(connectionOptions.urlContexts)
    follow(connectionOptions.shortcutItem)
    #if targetEnvironment(simulator)
    // CI's simulator run opens a book as Files' Open in does, then starts the
    // app from its icon's menu. Simulator builds only, so it is not in the IPA.
    let environment = ProcessInfo.processInfo.environment
    if let path = environment["MANGAYOMI_OPEN_FILE"] {
      OpenedFiles.take([(url: URL(fileURLWithPath: path), inPlace: true)])
    }
    if environment["MANGAYOMI_ICON_MENU"] != nil {
      follow(UIApplication.shared.shortcutItems?.first)
    }
    #endif
  }

  override func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    follow(shortcutItem)
    completionHandler(true)
  }

  /// Follows the link an item of the icon's menu has for its type.
  private func follow(_ item: UIApplicationShortcutItem?) {
    guard let item, let link = URL(string: item.type) else { return }
    nativeLog.notice("[icon menu] \(item.type, privacy: .public)")
    AppLinks.shared.handleLink(url: link)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    OpenedFiles.take(URLContexts)
    let links = URLContexts.filter { !$0.url.isFileURL }
    if !links.isEmpty {
      super.scene(scene, openURLContexts: links)
    }
  }
}
