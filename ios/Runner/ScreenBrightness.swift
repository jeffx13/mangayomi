import Flutter
import UIKit

/// The screen's brightness as a reader sets it (ScreenBrightness in Dart).
final class ScreenBrightness {
  static let shared = ScreenBrightness()

  // The screen's brightness before a reader set its own, given back on
  // "reset".
  private var brightnessBeforeReading: CGFloat?

  func attach(_ messenger: FlutterBinaryMessenger) {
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
      case "reducesTransparency":
        result(UIAccessibility.isReduceTransparencyEnabled)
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
  }
}
