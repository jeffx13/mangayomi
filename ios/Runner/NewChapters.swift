import BackgroundTasks
import Flutter
import Network
import UIKit
import UserNotifications
import app_links

/// Dart does the looking (lib/services/new_chapters). The app asks ("idle")
/// before it opens the database that has.
final class NewChapters: NSObject, UNUserNotificationCenterDelegate {
  static let shared = NewChapters()

  private static let taskId = "app.tabiyomi.refresh"
  private static let enabledKey = "newChapterNotifications"
  private static let channelName = "com.kodjodevf.mangayomi.notifications"

  private var appChannel: FlutterMethodChannel?
  private var engine: FlutterEngine?
  private var engineChannel: FlutterMethodChannel?
  private var task: BGTask?
  /// The app's calls waiting for the other engine to be done.
  private var waiting: [FlutterResult] = []

  private var enabled: Bool { UserDefaults.standard.bool(forKey: Self.enabledKey) }

  /// To be called before launch ends, as BackgroundTasks requires.
  func register() {
    UNUserNotificationCenter.current().delegate = self
    BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.taskId, using: .main) { task in
      self.run(task)
    }
    // The app's engine goes with its scene.
    _ = NotificationCenter.default.addObserver(forName: UIScene.didDisconnectNotification, object: nil, queue: .main) { _ in
      self.appChannel = nil
    }
  }

  /// The app's own engine, once it has one.
  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in self.handle(call, result) }
    appChannel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "idle":
      guard let engineChannel else { return result(nil) }
      waiting.append(result)
      engineChannel.invokeMethod("stop", arguments: nil)
      DispatchQueue.main.asyncAfter(deadline: .now() + 10) { self.release() }
    case "authorize":
      // No sound: the notifications are quiet.
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge]) { granted, _ in
        DispatchQueue.main.async { result(granted) }
      }
    case "blocked":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        DispatchQueue.main.async {
          if settings.authorizationStatus == .denied {
            result("notifications")
          } else if UIApplication.shared.backgroundRefreshStatus != .available {
            result("refresh")
          } else {
            result(nil)
          }
        }
      }
    case "post":
      post(call.arguments as? [String: Any] ?? [:], result)
    case "badge":
      let count = call.arguments as? Int ?? 0
      UNUserNotificationCenter.current().setBadgeCount(count, withCompletionHandler: nil)
      result(nil)
    case "withdraw":
      UNUserNotificationCenter.current().removeAllDeliveredNotifications()
      result(nil)
    case "schedule":
      UserDefaults.standard.set(call.arguments as? Bool ?? false, forKey: Self.enabledKey)
      schedule()
      result(nil)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func post(_ arguments: [String: Any], _ result: @escaping FlutterResult) {
    let content = UNMutableNotificationContent()
    content.title = arguments["title"] as? String ?? ""
    content.body = arguments["body"] as? String ?? ""
    content.userInfo = ["link": arguments["link"] as? String ?? ""]
    content.threadIdentifier = "new-chapters"
    content.badge = (arguments["badge"] as? Int).map { NSNumber(value: $0) }
    // Listed without lighting up the screen or making a sound.
    content.interruptionLevel = .passive
    if let image = arguments["image"] as? String,
       let cover = try? UNNotificationAttachment(identifier: "cover", url: URL(fileURLWithPath: image), options: nil) {
      content.attachments = [cover]
    }
    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
    UNUserNotificationCenter.current().add(request) { _ in
      DispatchQueue.main.async { result(nil) }
    }
  }

  /// Asks for the next refresh, unless one is waiting already.
  private func schedule() {
    let scheduler = BGTaskScheduler.shared
    guard enabled else {
      scheduler.cancel(taskRequestWithIdentifier: Self.taskId)
      return
    }
    scheduler.getPendingTaskRequests { pending in
      if pending.contains(where: { $0.identifier == Self.taskId }) { return }
      let request = BGAppRefreshTaskRequest(identifier: Self.taskId)
      request.earliestBeginDate = Date(timeIntervalSinceNow: 60 * 60)
      try? scheduler.submit(request)
    }
  }

  private func run(_ task: BGTask) {
    schedule()
    guard enabled, !ProcessInfo.processInfo.isLowPowerModeEnabled, self.task == nil, engine == nil else {
      task.setTaskCompleted(success: true)
      return
    }
    self.task = task
    task.expirationHandler = {
      DispatchQueue.main.async {
        (self.engineChannel ?? self.appChannel)?.invokeMethod("stop", arguments: nil)
        // A moment to write what was found.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.finish(task, success: false) }
      }
    }
    // In case no answer ever comes.
    DispatchQueue.main.asyncAfter(deadline: .now() + 28) { self.finish(task, success: false) }
    network { online, unmetered in
      guard self.task === task else { return }
      guard online else {
        self.finish(task, success: true)
        return
      }
      let request: [String: Any] = ["seconds": 20, "unmetered": unmetered]
      if let channel = self.appChannel {
        channel.invokeMethod("round", arguments: request) { _ in self.finish(task, success: true) }
      } else {
        self.startEngine(request, task)
      }
    }
  }

  private func finish(_ done: BGTask, success: Bool) {
    guard task === done else { return }
    task = nil
    done.setTaskCompleted(success: success)
  }

  private func startEngine(_ request: [String: Any], _ task: BGTask) {
    let engine = FlutterEngine(name: "newChapters", project: nil, allowHeadlessExecution: true)
    guard engine.run(withEntrypoint: "backgroundCheck", libraryURI: "package:mangayomi/background_check.dart") else {
      finish(task, success: false)
      return
    }
    // Sources use plugins, a web view among them.
    GeneratedPluginRegistrant.register(with: engine)
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: engine.binaryMessenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "request":
        result(request)
      case "done":
        result(nil)
        self.finish(task, success: call.arguments as? Bool ?? false)
        // The database is closed by now.
        DispatchQueue.main.async {
          self.engineChannel = nil
          self.engine?.destroyContext()
          self.engine = nil
          self.release()
        }
      default:
        self.handle(call, result)
      }
    }
    self.engine = engine
    engineChannel = channel
  }

  private func release() {
    let calls = waiting
    waiting = []
    calls.forEach { $0(nil) }
  }

  /// Whether there is a network now, and one that costs nothing: not mobile
  /// data, a hotspot or in Low Data Mode.
  private func network(_ done: @escaping (_ online: Bool, _ unmetered: Bool) -> Void) {
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { path in
      monitor.pathUpdateHandler = nil
      monitor.cancel()
      done(path.status == .satisfied, !path.isExpensive && !path.isConstrained)
    }
    monitor.start(queue: .main)
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.list, .badge])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if response.actionIdentifier == UNNotificationDefaultActionIdentifier,
       let link = response.notification.request.content.userInfo["link"] as? String,
       let url = URL(string: link) {
      AppLinks.shared.handleLink(url: url)
    }
    completionHandler()
  }
}
