import AVFoundation
import Flutter
import MediaPlayer
import UIKit

// iOS cannot take the buttons, so the volume is watched and set back to half
// after each press.
final class VolumeKeys {
  static let shared = VolumeKeys()

  private var channel: FlutterMethodChannel?
  private var volumeObservation: NSKeyValueObservation?
  private var volumeView: MPVolumeView?
  private var volumeBeforeReading: Float = 0.5
  /// The volume this app is setting, so the change it causes is not taken
  /// for a button press.
  private var volumeTarget: Float?

  func attach(_ messenger: FlutterBinaryMessenger) {
    let volumeChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.volume_keys",
      binaryMessenger: messenger
    )
    channel = volumeChannel
    volumeChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "enable":
        self?.enable()
        result(nil)
      case "disable":
        self?.disable()
        result(nil)
      case "showVolume":
        // The player's, left by package:volume_controller; not the reader's.
        UIApplication.shared.foremostWindow?.subviews
          .filter { $0 is MPVolumeView && $0 !== self?.volumeView }
          .forEach { $0.removeFromSuperview() }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
  }

  private func enable() {
    guard volumeObservation == nil else { return }
    let session = AVAudioSession.sharedInstance()
    // outputVolume only reports changes while the session is active.
    AudioSession.shared.volumeKeysOn = true
    AudioSession.shared.apply()
    volumeBeforeReading = session.outputVolume

    // Off screen and nearly transparent: present, so the system shows no
    // volume panel, and its slider is how the volume is set back.
    let view = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))
    view.alpha = 0.01
    UIApplication.shared.foremostWindow?.addSubview(view)
    volumeView = view

    // Half, so a press either way changes it.
    setSystemVolume(0.5)
    volumeObservation = session.observe(\.outputVolume, options: [.old, .new]) {
      [weak self] _, change in
      guard let new = change.newValue, let old = change.oldValue, new != old else { return }
      DispatchQueue.main.async {
        guard let self, self.volumeObservation != nil else { return }
        // Ignore this app's own change. A time window instead missed quick
        // presses.
        if let target = self.volumeTarget, abs(new - target) < 0.01 {
          self.volumeTarget = nil
          return
        }
        self.channel?.invokeMethod("press", arguments: new > old ? "up" : "down")
        self.setSystemVolume(0.5)
      }
    }
  }

  private func disable() {
    guard volumeObservation != nil else { return }
    volumeObservation?.invalidate()
    volumeObservation = nil
    setSystemVolume(volumeBeforeReading)
    AudioSession.shared.volumeKeysOn = false
    AudioSession.shared.apply()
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
}
