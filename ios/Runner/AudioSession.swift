import AVFoundation

/// The app's one audio session, set up for whatever owns the sound just now.
final class AudioSession {
  static let shared = AudioSession()

  // What owns the session: a dictionary's recording, read-aloud, a video or the
  // volume buttons; and the session as it was before any of them.
  private var recordingOn = false
  var spokenAudioOn = false
  var videoOn = false
  /// The player has a book or another file of sound.
  var soundOn = false
  var volumeKeysOn = false
  private var sessionBefore: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
  private let audioSessionQueue = DispatchQueue(label: "com.kodjodevf.mangayomi.audio_session")

  /// Audio that mixes gets no lock screen controls; only the volume keys mix.
  /// [endingDuck] ends the session first, so ducked apps recover.
  func apply(endingDuck: Bool = false) {
    let session = AVAudioSession.sharedInstance()
    let recording = recordingOn, spoken = spokenAudioOn, video = videoOn
    guard recording || spoken || video || volumeKeysOn else {
      guard let (category, mode, options) = sessionBefore else { return }
      sessionBefore = nil
      // Off the main thread, as it waits for the sound to stop.
      audioSessionQueue.async {
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
        try? session.setCategory(category, mode: mode, options: options)
      }
      return
    }
    let configure: () -> Void = { [self] in
      if sessionBefore == nil {
        sessionBefore = (session.category, session.mode, session.categoryOptions)
      }
      if recording {
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
      } else if spoken {
        try? session.setCategory(.playback, mode: .spokenAudio, options: [])
      } else if video {
        try? session.setCategory(.playback, mode: playerMode, options: [])
        return
      } else {
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
      }
      try? session.setActive(true)
    }
    guard endingDuck else {
      audioSessionQueue.sync(execute: configure)
      return
    }
    audioSessionQueue.async {
      try? session.setActive(false, options: .notifyOthersOnDeactivation)
      configure()
    }
  }

  /// Under spoken audio a map's voice pauses the book instead of talking over
  /// it.
  private var playerMode: AVAudioSession.Mode { soundOn ? .spokenAudio : .moviePlayback }

  /// mpv sets the session up for a film each time it opens the sound.
  func keepPlayerMode() {
    guard videoOn, !recordingOn, !spokenAudioOn else { return }
    let mode = playerMode
    audioSessionQueue.async {
      let session = AVAudioSession.sharedInstance()
      if session.mode != mode { try? session.setMode(mode) }
    }
  }

  /// An interruption is over, which took the session from the player.
  func takeBack() {
    guard videoOn else { return }
    audioSessionQueue.sync { try? AVAudioSession.sharedInstance().setActive(true) }
  }

  /// A word's recording starts or is over (Lookup).
  func setRecording(_ on: Bool) {
    guard on != recordingOn else { return }
    recordingOn = on
    apply(endingDuck: !on)
  }
}
