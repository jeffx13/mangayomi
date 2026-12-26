import BackgroundTasks
import Flutter
import UIKit
import os

/// iOS 26's continued processing tasks, for downloads and library updates the
/// person started (ContinuedWork in Dart). Older iOS refuses every task.
final class ContinuedWork {
  static let shared = ContinuedWork()

  private struct Card {
    let title: String
    let subtitle: String
    let done: Int64
    let total: Int64

    init(_ arguments: [String: Any]) {
      title = arguments["title"] as? String ?? ""
      subtitle = arguments["subtitle"] as? String ?? ""
      done = (arguments["done"] as? NSNumber)?.int64Value ?? 0
      total = (arguments["total"] as? NSNumber)?.int64Value ?? 0
    }
  }

  private var channel: FlutterMethodChannel?
  /// What each kind's card says, from the submission until the end.
  private var cards: [String: Card] = [:]
  private var tasks: [String: BGTask] = [:]
  /// Whether each identifier's launch handler was taken: a second registration
  /// would end the app.
  private var registered: [String: Bool] = [:]

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "com.kodjodevf.mangayomi.continued_work", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in self.handle(call, result) }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    let kind = arguments["kind"] as? String ?? ""
    switch call.method {
    case "start":
      guard #available(iOS 26.0, *) else { return result(false) }
      result(start(kind, Card(arguments)))
    case "update":
      if cards[kind] != nil {
        cards[kind] = Card(arguments)
        if #available(iOS 26.0, *) { show(kind) }
      }
      result(nil)
    case "end":
      end(kind)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The bundle ID first, as iOS requires; Info.plist permits the wildcard.
  private func identifier(_ kind: String) -> String {
    "\(Bundle.main.bundleIdentifier ?? "").continued.\(kind)"
  }

  @available(iOS 26.0, *)
  private func start(_ kind: String, _ card: Card) -> Bool {
    if cards[kind] != nil { return true }
    let id = identifier(kind)
    if registered[id] == nil {
      registered[id] = BGTaskScheduler.shared.register(forTaskWithIdentifier: id, using: .main) { task in
        self.run(kind, task)
      }
    }
    guard registered[id] == true else { return false }
    let request = BGContinuedProcessingTaskRequest(identifier: id, title: card.title, subtitle: card.subtitle)
    // Now or not at all: queued, it could start long after the work.
    request.strategy = .fail
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      nativeLog.notice("[continued work] \(kind, privacy: .public): \(error.localizedDescription, privacy: .public)")
      return false
    }
    cards[kind] = card
    return true
  }

  private func run(_ kind: String, _ task: BGTask) {
    guard #available(iOS 26.0, *), cards[kind] != nil else { return task.setTaskCompleted(success: true) }
    tasks[kind] = task
    task.expirationHandler = {
      DispatchQueue.main.async { self.expire(kind, task) }
    }
    show(kind)
  }

  @available(iOS 26.0, *)
  private func show(_ kind: String) {
    guard let task = tasks[kind] as? BGContinuedProcessingTask, let card = cards[kind] else { return }
    task.progress.totalUnitCount = card.total
    task.progress.completedUnitCount = card.done
    task.updateTitle(card.title, subtitle: card.subtitle)
  }

  /// iOS ended the task: its card's Stop button, or iOS itself.
  private func expire(_ kind: String, _ task: BGTask) {
    guard tasks[kind] === task else { return }
    tasks[kind] = nil
    cards[kind] = nil
    var given = false
    let give: () -> Void = {
      if given { return }
      given = true
      task.setTaskCompleted(success: false)
    }
    // Dart stops first: iOS may suspend the app once the task is given back.
    channel?.invokeMethod("ended", arguments: kind) { _ in give() }
    DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: give)
  }

  private func end(_ kind: String) {
    guard cards.removeValue(forKey: kind) != nil else { return }
    if let task = tasks.removeValue(forKey: kind) {
      task.setTaskCompleted(success: true)
    } else {
      BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: identifier(kind))
    }
  }
}
