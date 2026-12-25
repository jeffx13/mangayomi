import Flutter
import UIKit

/// The short time iOS gives to finish what runs as the app is left.
final class BackgroundTime {
  static let shared = BackgroundTime()

  private var tasks: [String: UIBackgroundTaskIdentifier] = [:]

  func attach(_ messenger: FlutterBinaryMessenger) {
    let backgroundTaskChannel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.background_task",
      binaryMessenger: messenger
    )
    backgroundTaskChannel.setMethodCallHandler({
      [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "begin":
        let args = call.arguments as? Dictionary<String, Any>
        let name = args?["name"] as? String ?? "Tabiyomi background task"
        let identifier = UUID().uuidString
        let task = UIApplication.shared.beginBackgroundTask(withName: name) {
          self?.end(identifier)
        }
        if task == .invalid {
          result(nil)
        } else {
          self?.tasks[identifier] = task
          result(identifier)
        }
      case "end":
        let args = call.arguments as? Dictionary<String, Any>
        if let identifier = args?["identifier"] as? String { self?.end(identifier) }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    })
  }

  private func end(_ identifier: String) {
    guard let task = tasks.removeValue(forKey: identifier) else { return }
    UIApplication.shared.endBackgroundTask(task)
  }
}
