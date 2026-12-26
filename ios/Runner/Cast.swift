import AVFoundation
import AVKit
import Flutter
import UIKit

/// CastPlatform in Dart: the Bonjour search, AirPlay, and a silent sound that
/// keeps the app running while a Chromecast plays.
final class Cast: NSObject, NetServiceBrowserDelegate, NetServiceDelegate {
  private let channel: FlutterMethodChannel
  private var browser: NetServiceBrowser?
  private var services: [NetService] = []
  private var devices: [String: [String: Any]] = [:]
  private var routeObserver: NSObjectProtocol?
  private var interruptionObserver: NSObjectProtocol?
  private var player: AVPlayer?
  private var observations: [NSKeyValueObservation] = []
  private var timeObserver: Any?
  private var endObserver: NSObjectProtocol?
  private var silence: AVAudioPlayer?
  private var rate: Float = 1

  init(registrar: FlutterApplicationRegistrar) {
    channel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.cast",
      binaryMessenger: registrar.messenger()
    )
    super.init()
    registrar.register(RoutePickerFactory(), withId: "com.kodjodevf.mangayomi.route_picker")
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(nil) }
      let arguments = call.arguments
      switch call.method {
      case "browse":
        self.browse(arguments as? Bool ?? false)
      case "watchRoute":
        self.watchRoute(arguments as? Bool ?? false)
      case "load":
        let args = arguments as? [String: Any] ?? [:]
        guard let text = args["url"] as? String, let url = URL(string: text) else {
          self.channel.invokeMethod("failed", arguments: "bad address")
          break
        }
        self.load(
          url,
          at: args["position"] as? Double ?? 0,
          play: args["play"] as? Bool ?? true,
          subtitle: args["subtitle"] as? Int
        )
      case "play":
        self.play()
      case "rate":
        self.rate = Float(arguments as? Double ?? 1)
        if let player = self.player, player.timeControlStatus != .paused {
          player.rate = self.rate
        }
      case "pause":
        self.player?.pause()
      case "seek":
        let seconds = arguments as? Double ?? 0
        self.player?.seek(to: CMTime(seconds: seconds, preferredTimescale: 600))
      case "track":
        self.showTrack(arguments as? Int)
      case "unload":
        self.unload()
      case "silence":
        self.keepAwake(arguments as? Bool ?? false)
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
    // A call or Siri stops the silence too, and the app with it.
    interruptionObserver = NotificationCenter.default.addObserver(
      forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
    ) { [weak self] note in
      let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
      if type == AVAudioSession.InterruptionType.ended.rawValue {
        self?.silence?.play()
      }
    }
  }

  // MARK: Finding Cast devices

  private func browse(_ on: Bool) {
    browser?.stop()
    browser = nil
    services = []
    devices = [:]
    guard on else { return }
    let browser = NetServiceBrowser()
    browser.delegate = self
    browser.searchForServices(ofType: "_googlecast._tcp.", inDomain: "local.")
    self.browser = browser
  }

  func netServiceBrowser(
    _ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool
  ) {
    services.append(service)
    service.delegate = self
    service.resolve(withTimeout: 8)
  }

  func netServiceBrowser(
    _ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool
  ) {
    services.removeAll { $0 == service }
    if devices.removeValue(forKey: service.name) != nil { reportDevices() }
  }

  func netServiceDidResolveAddress(_ sender: NetService) {
    guard let host = Cast.ipv4(sender.addresses) ?? sender.hostName else { return }
    var text: [String: String] = [:]
    if let record = sender.txtRecordData() {
      for (key, value) in NetService.dictionary(fromTXTRecord: record) {
        text[key] = String(data: value, encoding: .utf8)
      }
    }
    var device: [String: Any] = [
      "id": text["id"] ?? sender.name,
      "name": text["fn"] ?? sender.name,
      "host": host,
      "port": sender.port,
    ]
    if let model = text["md"] { device["model"] = model }
    devices[sender.name] = device
    reportDevices()
  }

  private func reportDevices() {
    channel.invokeMethod("devices", arguments: Array(devices.values))
  }

  private static func ipv4(_ addresses: [Data]?) -> String? {
    for data in addresses ?? [] {
      let found: String? = data.withUnsafeBytes { (raw: UnsafeRawBufferPointer) -> String? in
        guard let address = raw.baseAddress?.assumingMemoryBound(to: sockaddr.self),
              address.pointee.sa_family == sa_family_t(AF_INET)
        else { return nil }
        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        guard getnameinfo(
          address, socklen_t(data.count), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST
        ) == 0 else { return nil }
        return String(cString: host)
      }
      if let found { return found }
    }
    return nil
  }

  // MARK: AirPlay

  private func watchRoute(_ on: Bool) {
    if let observer = routeObserver { NotificationCenter.default.removeObserver(observer) }
    routeObserver = nil
    guard on else { return }
    routeObserver = NotificationCenter.default.addObserver(
      forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.reportRoute() }
    reportRoute()
  }

  private func reportRoute() {
    // A mirrored screen shows the picture on the TV as it is.
    let name = UIScreen.screens.count > 1
      ? nil
      : AVAudioSession.sharedInstance().currentRoute.outputs
          .first { $0.portType == .airPlay }?.portName
    channel.invokeMethod("route", arguments: name)
  }

  private func load(_ url: URL, at seconds: Double, play: Bool, subtitle: Int?) {
    unload()
    rate = 1
    let item = AVPlayerItem(url: url)
    let player = AVPlayer(playerItem: item)
    player.allowsExternalPlayback = true
    player.usesExternalPlaybackWhileExternalScreenIsActive = true
    // Or the system's caption preference picks over the app's choice.
    player.appliesMediaSelectionCriteriaAutomatically = false
    if seconds > 0 { player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600)) }
    observations = [
      item.observe(\.status) { [weak self] item, _ in
        DispatchQueue.main.async {
          if item.status == .failed {
            self?.channel.invokeMethod(
              "failed", arguments: item.error?.localizedDescription ?? "cannot play"
            )
          } else {
            self?.report()
          }
        }
      },
      player.observe(\.timeControlStatus) { [weak self] _, _ in
        DispatchQueue.main.async { self?.report() }
      },
      player.observe(\.isExternalPlaybackActive) { [weak self] _, _ in
        DispatchQueue.main.async { self?.report() }
      },
    ]
    timeObserver = player.addPeriodicTimeObserver(
      forInterval: CMTime(seconds: 1, preferredTimescale: 600), queue: .main
    ) { [weak self] _ in self?.report() }
    endObserver = NotificationCenter.default.addObserver(
      forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
    ) { [weak self] _ in self?.channel.invokeMethod("ended", arguments: nil) }
    self.player = player
    if let subtitle { showTrack(subtitle) }
    if play { self.play() }
  }

  /// The subtitle at that place among the playlist's, or none.
  private func showTrack(_ index: Int?) {
    guard let item = player?.currentItem else { return }
    Task { @MainActor in
      guard let group = try? await item.asset.loadMediaSelectionGroup(for: .legible)
      else { return }
      if let index {
        if group.options.indices.contains(index) { item.select(group.options[index], in: group) }
      } else {
        item.select(nil, in: group)
      }
    }
  }

  // AVPlayer's own play() goes back to the usual speed.
  private func play() {
    player?.play()
    if rate != 1 { player?.rate = rate }
  }

  private func report() {
    guard let player, let item = player.currentItem else { return }
    let position = player.currentTime().seconds
    var state: [String: Any] = [
      "position": position.isFinite ? max(0, position) : 0,
      "playing": player.timeControlStatus == .playing,
      "buffering": player.timeControlStatus == .waitingToPlayAtSpecifiedRate,
      "external": player.isExternalPlaybackActive,
      "ready": item.status == .readyToPlay,
    ]
    let duration = item.duration.seconds
    if duration.isFinite && duration > 0 { state["duration"] = duration }
    channel.invokeMethod("playback", arguments: state)
  }

  private func unload() {
    observations.forEach { $0.invalidate() }
    observations = []
    if let observer = timeObserver { player?.removeTimeObserver(observer) }
    timeObserver = nil
    if let observer = endObserver { NotificationCenter.default.removeObserver(observer) }
    endObserver = nil
    player?.pause()
    player?.replaceCurrentItem(with: nil)
    player = nil
  }

  // MARK: Staying awake

  /// iOS soon suspends a silent app, with the lock screen's buttons and the
  /// TV's proxy. The video's audio session is already set.
  private func keepAwake(_ on: Bool) {
    guard on else {
      silence?.stop()
      silence = nil
      return
    }
    if silence == nil {
      silence = try? AVAudioPlayer(data: Cast.quiet)
      silence?.numberOfLoops = -1
    }
    try? AVAudioSession.sharedInstance().setActive(true)
    silence?.play()
  }

  /// A second of silence as a WAV: 8 kHz, one channel, 16 bits.
  private static let quiet: Data = {
    let bytes = 16000
    var data = Data()
    func tag(_ text: String) { data.append(contentsOf: Array(text.utf8)) }
    func long(_ value: UInt32) {
      withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
    func short(_ value: UInt16) {
      withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
    tag("RIFF")
    long(UInt32(36 + bytes))
    tag("WAVE")
    tag("fmt ")
    long(16)
    short(1)
    short(1)
    long(8000)
    long(16000)
    short(2)
    short(16)
    tag("data")
    long(UInt32(bytes))
    data.append(Data(count: bytes))
    return data
  }()
}

private final class RoutePickerFactory: NSObject, FlutterPlatformViewFactory {
  func create(
    withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?
  ) -> FlutterPlatformView {
    RoutePickerView(frame: frame)
  }
}

private final class RoutePickerView: NSObject, FlutterPlatformView {
  private let picker: RoutePicker

  init(frame: CGRect) {
    picker = RoutePicker(frame: frame)
    picker.prioritizesVideoDevices = true
    // The row under it draws the icon and the name.
    picker.tintColor = .clear
    picker.activeTintColor = .clear
    picker.backgroundColor = .clear
    super.init()
  }

  func view() -> UIView { picker }
}

/// AVRoutePickerView whose button fills it, so that all of a row opens the list.
private final class RoutePicker: AVRoutePickerView {
  override func layoutSubviews() {
    super.layoutSubviews()
    subviews.compactMap { $0 as? UIButton }.forEach { $0.frame = bounds }
  }
}
