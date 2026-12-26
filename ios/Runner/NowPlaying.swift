import AVFoundation
import Flutter
import MediaPlayer
import UIKit

// NowPlaying in Dart, and what should pause it.
final class NowPlaying {
  static let shared = NowPlaying()

  private var channel: FlutterMethodChannel?
  private var nowPlayingTargets: [(MPRemoteCommand, Any)] = []
  private var nowPlayingCommandsKey = ""
  private var nowPlayingArtworkKey: String?
  private var nowPlayingArtwork: MPMediaItemArtwork?
  private var audioSessionObservers: [NSObjectProtocol] = []

  func attach(_ messenger: FlutterBinaryMessenger) {
    let nowPlaying = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.now_playing",
      binaryMessenger: messenger
    )
    channel = nowPlaying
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
        AudioSession.shared.videoOn = call.arguments as? Bool ?? false
        AudioSession.shared.apply()
        result(nil)
      case "spokenAudio":
        AudioSession.shared.spokenAudioOn = call.arguments as? Bool ?? false
        // A word's recording, at its end, would close the session under the
        // voice.
        if AudioSession.shared.spokenAudioOn { Lookup.stop() }
        AudioSession.shared.apply()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    observeAudioSession()
  }

  private func updateNowPlaying(_ args: [String: Any]) {
    AudioSession.shared.soundOn = args["sound"] as? Bool ?? false
    AudioSession.shared.keepPlayerMode()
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
        self?.channel?.invokeMethod("command", arguments: ["name": name, "value": argument])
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

  /// A call or Siri gives playback back with whether to resume; unplugging
  /// pauses, as iOS players do.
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
        name = "interrupted"
      } else {
        let options = AVAudioSession.InterruptionOptions(
          rawValue: info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
        let resume = options.contains(.shouldResume)
        if resume { AudioSession.shared.takeBack() }
        name = resume ? "resume" : "interruptionEnded"
      }
      self?.channel?.invokeMethod("command", arguments: ["name": name, "value": NSNull()])
    })
    audioSessionObservers.append(center.addObserver(
      forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main
    ) { [weak self] note in
      AudioSession.shared.keepPlayerMode()
      guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
            AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable
      else { return }
      self?.channel?.invokeMethod("command", arguments: ["name": "routeLost", "value": NSNull()])
    })
  }
}
