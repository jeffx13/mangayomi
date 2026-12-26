import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    PictureText.attach(flutterViewController.engine.binaryMessenger)
    HeardTextChannel.shared.attach(flutterViewController.engine.binaryMessenger)
    OpenedVideos.shared.attach(flutterViewController)

    super.awakeFromNib()
  }
}

/// Videos opened with the app from the Finder, for Dart to take
/// (lib/services/local_books/opened_files.dart).
final class OpenedVideos: NSObject, FlutterAppLifecycleDelegate {
  static let shared = OpenedVideos()

  private var channel: FlutterMethodChannel?
  private var waiting: [[String: String]] = []

  func attach(_ controller: FlutterViewController) {
    channel = FlutterMethodChannel(
      name: "com.kodjodevf.mangayomi.opened_files",
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel?.setMethodCallHandler({ [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      guard call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self?.waiting ?? [])
      self?.waiting.removeAll()
    })
    controller.registrar(forPlugin: "OpenedVideos").addApplicationDelegate(self)
  }

  func handleOpen(_ urls: [URL]) -> Bool {
    let files = urls.filter { $0.isFileURL }
    guard !files.isEmpty else { return false }
    waiting.append(contentsOf: files.map { ["name": $0.lastPathComponent, "path": $0.path] })
    channel?.invokeMethod("opened", arguments: nil)
    return true
  }
}

