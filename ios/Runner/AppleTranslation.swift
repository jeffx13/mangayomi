import Flutter
import NaturalLanguage
import SwiftUI
import Translation
import UIKit
import os

/// Before iOS 26 the Translation framework works only from SwiftUI, so an
/// invisible view hosts it; the download prompt needs a visible one.
enum AppleTranslation {
  /// Adds [view] behind the front screen, out of sight. Returns, and passes
  /// to the view, a closure that removes it; nil when there is no screen.
  @discardableResult
  static func host<V: View>(_ view: (@escaping () -> Void) -> V) -> (() -> Void)? {
    guard let top = Lookup.top() else { return nil }
    var hosting: UIViewController?
    let remove = {
      DispatchQueue.main.async {
        hosting?.willMove(toParent: nil)
        hosting?.view.removeFromSuperview()
        hosting?.removeFromParent()
        hosting = nil
      }
    }
    let controller = UIHostingController(rootView: view(remove))
    hosting = controller
    controller.view.backgroundColor = .clear
    controller.view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
    controller.view.alpha = 0.011
    top.addChild(controller)
    top.view.addSubview(controller.view)
    controller.didMove(toParent: top)
    return remove
  }

  /// Detects the language of [text] with NaturalLanguage, using the book's
  /// language [hint] for words too short to tell.
  static func detect(_ text: String, hint: String) -> String? {
    let recognizer = NLLanguageRecognizer()
    let tag = hint.lowercased().replacingOccurrences(of: "_", with: "-")
    if tag.hasPrefix("zh") {
      let traditional = ["hant", "tw", "hk", "mo"].contains { tag.contains($0) }
      let chinese: NLLanguage = traditional ? .traditionalChinese : .simplifiedChinese
      recognizer.languageHints = [chinese: 0.9]
    } else if let base = tag.split(separator: "-").first {
      recognizer.languageHints = [NLLanguage(rawValue: String(base)): 0.9]
    }
    recognizer.processString(text)
    if let language = recognizer.dominantLanguage, language != .undetermined {
      return language.rawValue
    }
    return hint.isEmpty ? nil : hint
  }

  /// A language code in the form Dart uses: `en`, `zh-Hans`.
  static func code(of language: Locale.Language) -> String {
    let full = Locale.Language(identifier: language.maximalIdentifier)
    let base = full.languageCode?.identifier ?? language.minimalIdentifier
    if base == "zh", let script = full.script?.identifier { return "zh-\(script)" }
    return base
  }

  /// Answers `text`, or a `status` (download, unsupported, same, unknown,
  /// error), and the `source` detected. Never prompts to download.
  @available(iOS 18.0, *)
  static func translate(text: String, lang: String, target: String, result: @escaping FlutterResult) {
    let once = Once(result)
    let started = Date()
    // Every outcome goes to the device log, which can be read over USB; the
    // first one is the answer (main thread only).
    var answered = false
    let answer: ([String: Any]) -> Void = { value in
      guard !answered else { return }
      answered = true
      let ms = Int(Date().timeIntervalSince(started) * 1000)
      let status = value["status"] as? String ?? "done"
      let source = value["source"] as? String ?? "?"
      let message = value["message"] as? String ?? ""
      nativeLog.notice(
        "[lookup] translate \(status, privacy: .public) from \(source, privacy: .public) in \(ms, privacy: .public) ms \(message, privacy: .public)"
      )
      once(value)
    }
    Task { @MainActor in
      guard let source = detect(text, hint: lang) else { return answer(["status": "unknown"]) }
      let from = Locale.Language(identifier: source)
      let to = Locale.Language(identifier: target)
      if code(of: from) == code(of: to) {
        return answer(["status": "same", "source": source])
      }
      switch await LanguageAvailability().status(from: from, to: to) {
      case .installed: break
      case .supported: return answer(["status": "download", "source": source])
      default: return answer(["status": "unsupported", "source": source])
      }
      let done: (String?, String?) -> Void = { translated, failure in
        if let translated {
          answer(["text": translated, "source": source])
        } else {
          answer(["status": "error", "message": failure ?? "", "source": source])
        }
      }
      // From when the session starts: a translation that never answers shows
      // an error instead of a spinner.
      DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
        answer(["status": "error", "message": "no answer in 20 s", "source": source])
      }
      if #available(iOS 26.0, *) {
        do {
          let session = TranslationSession(installedSource: from, target: to)
          done(try await session.translate(text).targetText, nil)
        } catch {
          let e = error as NSError
          done(nil, "\(e.domain) \(e.code): \(e.localizedDescription)")
        }
        return
      }
      // Before iOS 26 a session is only available from SwiftUI. The languages are
      // downloaded, so it shows no prompt.
      let hide = host { remove in
        TranslateTask(configuration: .init(source: from, target: to), text: text) { translated, failure in
          done(translated, failure)
          remove()
        }
      }
      guard let hide else { return done(nil, "no screen to translate from") }
      DispatchQueue.main.asyncAfter(deadline: .now() + 20) { hide() }
    }
  }

  /// Asks to download the [source]-[target] language pair, over a sheet the
  /// reader sees, and waits for it; true once it is downloaded.
  @available(iOS 18.0, *)
  static func download(source: String, target: String, title: String, result: @escaping FlutterResult) {
    guard let top = Lookup.top() else { return result(false) }
    let answer = Once(result)
    weak var controller: UIViewController?
    let sheet = DownloadSheet(
      source: Locale.Language(identifier: source),
      target: Locale.Language(identifier: target),
      title: title
    ) { ready in
      answer(ready)
      DispatchQueue.main.async { controller?.dismiss(animated: true) }
    }
    let hosting = UIHostingController(rootView: sheet)
    hosting.sheetPresentationController?.detents = [.medium()]
    controller = hosting
    top.present(hosting, animated: true)
  }

  /// The languages Apple can translate into, each by its own name, with
  /// `installed` when the pair from [source] is downloaded.
  @available(iOS 18.0, *)
  static func languages(source: String, result: @escaping FlutterResult) {
    Task { @MainActor in
      let availability = LanguageAvailability()
      let from = source.isEmpty ? nil : Locale.Language(identifier: source)
      var seen = Set<String>()
      var out: [[String: Any]] = []
      for language in await availability.supportedLanguages {
        let id = code(of: language)
        guard seen.insert(id).inserted else { continue }
        var installed = false
        if let from, id != code(of: from) {
          installed = await availability.status(from: from, to: language) == .installed
        }
        out.append([
          "code": id,
          "name": Locale(identifier: id).localizedString(forIdentifier: id) ?? id,
          "installed": installed,
        ])
      }
      result(out)
    }
  }
}

@available(iOS 18.0, *)
private struct TranslateTask: View {
  let configuration: TranslationSession.Configuration
  let text: String
  let done: (String?, String?) -> Void

  var body: some View {
    Color.clear.translationTask(configuration) { session in
      do {
        done(try await session.translate(text).targetText, nil)
      } catch {
        nativeLog.error("[lookup] translate failed: \(error.localizedDescription, privacy: .public)")
        done(nil, error.localizedDescription)
      }
    }
  }
}

/// The sheet iOS shows its download prompt over; it stays until the
/// languages are downloaded or the reader closes it.
@available(iOS 18.0, *)
private struct DownloadSheet: View {
  let source: Locale.Language
  let target: Locale.Language
  let title: String
  let done: (Bool) -> Void

  var body: some View {
    VStack(spacing: 16) {
      ProgressView()
      Text(title).font(.headline).multilineTextAlignment(.center)
    }
    .padding(32)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .translationTask(TranslationSession.Configuration(source: source, target: target)) { session in
      do {
        try await session.prepareTranslation()
        // This returns once the reader accepts; then wait for the download.
        let availability = LanguageAvailability()
        for _ in 0..<240 {
          if await availability.status(from: source, to: target) == .installed { return done(true) }
          try await Task.sleep(for: .milliseconds(500))
        }
        done(false)
      } catch {
        nativeLog.error("[lookup] download failed: \(error.localizedDescription, privacy: .public)")
        done(false)
      }
    }
    .onDisappear { done(false) }
  }
}
