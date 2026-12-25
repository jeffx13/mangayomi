import Flutter
import UIKit
import app_links
import os

/// The menu of the app's icon on the home screen.
enum IconMenu {
  static func attach(_ messenger: FlutterBinaryMessenger) {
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
  }

  /// Follows the link an item of the icon's menu has for its type.
  static func follow(_ item: UIApplicationShortcutItem?) {
    guard let item, let link = URL(string: item.type) else { return }
    nativeLog.notice("[icon menu] \(item.type, privacy: .public)")
    AppLinks.shared.handleLink(url: link)
  }
}
