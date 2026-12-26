import Flutter
import UIKit

/// The color of the app's icon (app_icon_picker.dart).
enum AppIcon {
  static func attach(_ messenger: FlutterBinaryMessenger) {
    // The color of the app's icon on the home screen: the primary AppIcon is
    // blue, each other color an alternate set named AppIcon-<color>.
    let appIcon = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.app_icon",
      binaryMessenger: messenger
    )
    appIcon.setMethodCallHandler({ (call: FlutterMethodCall, result: @escaping FlutterResult) in
      switch call.method {
      case "get":
        let name = UIApplication.shared.alternateIconName
        result(name.map { String($0.dropFirst("AppIcon-".count)) } ?? "blue")
      case "set":
        guard let color = call.arguments as? String else {
          result(FlutterError(code: "arguments", message: "no color", details: nil))
          return
        }
        UIApplication.shared.setAlternateIconName(color == "blue" ? nil : "AppIcon-\(color)") { error in
          // Called on a queue of UIKit's choosing.
          DispatchQueue.main.async {
            if let error {
              result(FlutterError(code: "icon", message: error.localizedDescription, details: nil))
            } else {
              result(nil)
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    })
  }
}
