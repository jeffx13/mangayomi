import Flutter
import UIKit

// PhoneOrientation in Dart. iOS reports it even with rotation lock on.
final class PhoneOrientation {
  static let shared = PhoneOrientation()

  private var deviceOrientationChannel: FlutterMethodChannel?
  private var orientationObservers: [NSObjectProtocol] = []

  func attach(_ messenger: FlutterBinaryMessenger) {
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
    // Named as the screen is to stand: the interface's left is the device's right.
    case .landscapeLeft: return "landscapeRight"
    case .landscapeRight: return "landscapeLeft"
    default: return nil  // face up or down, upside down, unknown
    }
  }

  private func stopOrientationReports() {
    guard !orientationObservers.isEmpty else { return }
    orientationObservers.forEach { NotificationCenter.default.removeObserver($0) }
    orientationObservers = []
    UIDevice.current.endGeneratingDeviceOrientationNotifications()
  }
}
