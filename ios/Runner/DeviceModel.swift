import Flutter
import os
#if canImport(FoundationModels)
import FoundationModels
#endif

#if canImport(FoundationModels)
/// Apple's on-device model as the lookup card asks it.
@available(iOS 26.0, *)
enum DeviceModel {
  /// Novels hold what the default guardrails refuse to have explained; these
  /// are Apple's for answering about a text that was given.
  static let model = SystemLanguageModel(useCase: .general, guardrails: .permissiveContentTransformations)

  static var state: String {
    switch model.availability {
    case .available: return "available"
    case .unavailable(.appleIntelligenceNotEnabled): return "off"
    case .unavailable(.modelNotReady): return "downloading"
    default: return "device"
    }
  }

  /// [text] after the sentence Apple gives for the person's locale, which the
  /// model was trained on.
  static func instructions(_ text: String) -> String {
    let locale = Locale.current.identifier
    return locale == "en_US" ? text : "The person's locale is \(locale). \(text)"
  }

  /// The kind of failure the card knows. Built with Xcode 27 the framework
  /// throws LanguageModelError instead.
  static func code(_ error: Error) -> String {
    guard let error = error as? LanguageModelSession.GenerationError else { return "error" }
    switch error {
    case .exceededContextWindowSize: return "tooLong"
    case .guardrailViolation, .refusal: return "blocked"
    case .unsupportedLanguageOrLocale: return "language"
    case .assetsUnavailable: return "downloading"
    case .rateLimited, .concurrentRequests: return "limit"
    default: return "error"
    }
  }
}
#endif

/// Answers Ask AI with Apple's model, sending the answer so far as it is
/// written. The session is kept, so a follow-up has what was said.
final class DeviceAsk: NSObject, FlutterStreamHandler {
  private var task: Task<Void, Never>?
  /// A LanguageModelSession, which only iOS 26 has.
  private var session: AnyObject?
  private var sessionId = ""
  private var answered = 0

  /// From Apple's on-device model (iOS 26, Apple Intelligence on); nil where it
  /// isn't available or fails.
  static func explain(word: String, sentence: String, target: String, lang: String, result: @escaping FlutterResult) {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      let answer = Once(result)
      // A model that doesn't answer in time leaves the line out.
      DispatchQueue.main.asyncAfter(deadline: .now() + 15) { answer(nil) }
      Task { @MainActor in
        let state = DeviceModel.state
        guard state == "available" else {
          nativeLog.notice("[lookup] explain unavailable: \(state, privacy: .public)")
          return answer(nil)
        }
        let english = Locale(identifier: "en")
        let language = english.localizedString(forIdentifier: target) ?? target
        let book = lang.isEmpty ? "a book" : "a book in \(english.localizedString(forIdentifier: lang) ?? lang)"
        let instructions = "You help someone reading \(book). Given a sentence and one word or phrase from it, "
          + "answer with what that word means in that sentence, in \(language), in a few words. "
          + "Answer with the meaning only: no explanation, no quotes, no other language."
        let session = LanguageModelSession(model: DeviceModel.model, instructions: DeviceModel.instructions(instructions))
        do {
          let reply = try await session.respond(
            to: "Sentence: \(sentence)\nWord: \(word)",
            options: GenerationOptions(temperature: 0.2, maximumResponseTokens: 40)
          )
          answer(reply.content)
        } catch {
          nativeLog.error("[lookup] explain failed: \(error.localizedDescription, privacy: .public)")
          answer(nil)
        }
      }
      return
    }
    #endif
    result(nil)
  }

  /// Whether Apple's model can answer: available, off, downloading, device
  /// (it can't run it) or unsupported (before iOS 26).
  static var availability: String {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      return DeviceModel.state
    }
    #endif
    return "unsupported"
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    task?.cancel()
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      let args = arguments as? [String: Any] ?? [:]
      let id = args["id"] as? String ?? ""
      let turns = args["turns"] as? Int ?? 0
      task = Task { @MainActor in
        let state = DeviceModel.state
        guard state == "available" else {
          events(FlutterError(code: state, message: nil, details: nil))
          events(FlutterEndOfEventStream)
          return
        }
        let kept = self.sessionId == id && self.answered == turns ? self.session as? LanguageModelSession : nil
        let session = kept ?? LanguageModelSession(
          model: DeviceModel.model,
          instructions: DeviceModel.instructions(args["instructions"] as? String ?? "")
        )
        let prompt = args[kept == nil ? "full" : "prompt"] as? String ?? ""
        // One stopped or failed partway is not one to go on with.
        self.session = nil
        do {
          let options = GenerationOptions(temperature: 0.3, maximumResponseTokens: 700)
          for try await partial in session.streamResponse(to: prompt, options: options) {
            if Task.isCancelled { return }
            events(partial.content)
          }
          if Task.isCancelled { return }
          self.session = session
          self.sessionId = id
          self.answered = max(turns, 0) + 1
        } catch {
          if Task.isCancelled { return }
          nativeLog.error("[lookup] ask failed: \(error.localizedDescription, privacy: .public)")
          events(FlutterError(code: DeviceModel.code(error), message: error.localizedDescription, details: nil))
        }
        events(FlutterEndOfEventStream)
      }
      return nil
    }
    #endif
    events(FlutterError(code: "unsupported", message: nil, details: nil))
    events(FlutterEndOfEventStream)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    task?.cancel()
    task = nil
    return nil
  }
}
