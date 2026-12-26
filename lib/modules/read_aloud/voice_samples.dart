import 'package:mangayomi/modules/read_aloud/voices.dart';

/// A sentence for a voice of [locale] to say before it is chosen, in its own
/// language; in English where there is none.
String voiceSample(String locale) {
  final tag = speechLocale(locale);
  return _samples[tag == 'zh-HK' ? 'yue' : tag] ??
      _samples[tag.split('-').first] ??
      _samples['en']!;
}

const _samples = {
  'ar': 'هكذا يبدو صوتي وأنا أقرأ لك.',
  'bg': 'Така звуча, когато ви чета.',
  'bn': 'আপনাকে পড়ে শোনানোর সময় আমার গলা এমন শোনায়।',
  'ca': 'Així sono quan et llegeixo.',
  'cs': 'Takhle zním, když vám čtu.',
  'da': 'Sådan lyder jeg, når jeg læser for dig.',
  'de': 'So klinge ich, wenn ich dir vorlese.',
  'el': 'Έτσι ακούγομαι όταν σας διαβάζω.',
  'en': 'This is how I sound when I read to you.',
  'es': 'Así sueno cuando te leo.',
  'fi': 'Tältä kuulostan, kun luen sinulle.',
  'fr': 'Voici ma voix quand je vous fais la lecture.',
  'he': 'כך אני נשמע כשאני קורא לך.',
  'hi': 'जब मैं आपको पढ़कर सुनाता हूँ, तो मेरी आवाज़ ऐसी होती है।',
  'hr': 'Ovako zvučim kad vam čitam.',
  'hu': 'Így hangzom, amikor felolvasok neked.',
  'id': 'Beginilah suara saya saat membacakan untuk Anda.',
  'it': 'Questa è la mia voce quando leggo per te.',
  'ja': '読み上げるときは、このような声になります。',
  'kn': 'ನಿಮಗೆ ಓದುವಾಗ ನನ್ನ ಧ್ವನಿ ಹೀಗಿರುತ್ತದೆ.',
  'ko': '제가 읽어 드리면 이런 목소리입니다.',
  'ms': 'Beginilah bunyi suara saya apabila membaca untuk anda.',
  'nb': 'Slik høres jeg ut når jeg leser for deg.',
  'nl': 'Zo klink ik als ik je voorlees.',
  'pl': 'Tak brzmię, gdy ci czytam.',
  'pt': 'É assim que eu soo quando leio para você.',
  'ro': 'Așa sună vocea mea când îți citesc.',
  'ru': 'Вот так звучит мой голос, когда я читаю вам.',
  'sk': 'Takto znie môj hlas, keď vám čítam.',
  'sl': 'Tako zvenim, ko vam berem.',
  'sv': 'Så här låter jag när jag läser för dig.',
  'ta': 'நான் உங்களுக்குப் படித்துக் காட்டும்போது என் குரல் இப்படித்தான் இருக்கும்.',
  'te': 'మీకు చదివి వినిపించేటప్పుడు నా గొంతు ఇలా ఉంటుంది.',
  'th': 'เวลาอ่านให้คุณฟัง เสียงของฉันเป็นแบบนี้',
  'tr': 'Size okurken sesim böyle duyulur.',
  'uk': 'Ось так звучить мій голос, коли я читаю вам.',
  'vi': 'Đây là giọng của tôi khi đọc cho bạn nghe.',
  'yue': '我讀俾你聽嘅時候，把聲就係噉。',
  'zh': '我为你朗读时，声音就是这样的。',
  'zh-TW': '我為你朗讀時，聲音就是這樣的。',
};
