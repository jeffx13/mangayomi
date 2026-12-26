/// Who reads the words in a picture.
enum PictureReader { device, google }

/// Help for someone who learns a language with videos, manga and books. All
/// of it is off until it is switched on in Settings > Learning.
class LearningOptions {
  /// A tapped word of a subtitle opens the word card.
  bool tapSubtitle = false;

  /// Line back, again and next line in the player's bar.
  bool lineButtons = false;

  /// The subtitle stays covered until it is held.
  bool hiddenLine = false;

  /// The language of a second subtitle under the first.
  String? secondSubtitle;

  /// Leaves the names of who speaks and [sounds] out of subtitles.
  bool plainSubtitles = false;

  /// A held speech bubble opens the word card.
  bool holdBubble = false;

  /// Null for the device's own where it has one.
  PictureReader? pictureReader;

  /// English words rarer than this many others get their meaning above them in
  /// books; 0 for none.
  int hardWords = 0;

  /// Who a name is and what happened so far, asked of the AI up to the page.
  bool askStory = false;

  LearningOptions();

  LearningOptions.fromJson(Map<String, dynamic> json) {
    tapSubtitle = json['tapSubtitle'] ?? tapSubtitle;
    lineButtons = json['lineButtons'] ?? lineButtons;
    hiddenLine = json['hiddenLine'] ?? hiddenLine;
    secondSubtitle = json['secondSubtitle'];
    plainSubtitles = json['plainSubtitles'] ?? plainSubtitles;
    holdBubble = json['holdBubble'] ?? holdBubble;
    pictureReader = PictureReader.values.asNameMap()[json['pictureReader']];
    hardWords = json['hardWords'] ?? hardWords;
    askStory = json['askStory'] ?? askStory;
  }

  Map<String, dynamic> toJson() => {
    'tapSubtitle': tapSubtitle,
    'lineButtons': lineButtons,
    'hiddenLine': hiddenLine,
    'secondSubtitle': secondSubtitle,
    'plainSubtitles': plainSubtitles,
    'holdBubble': holdBubble,
    'pictureReader': pictureReader?.name,
    'hardWords': hardWords,
    'askStory': askStory,
  };
}
