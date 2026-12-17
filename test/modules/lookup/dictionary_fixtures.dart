// Youdao's answers and an offline dictionary, for the dictionary's tests
// and the lookup card's.
import 'dart:convert';
import 'dart:typed_data';

/// Youdao's `ec` line, as its `l.i` holds it: a list of one string.
Map<String, dynamic> ecLine(String text) => {
  'tr': [
    {
      'l': {
        'i': [text],
      },
    },
  ],
};

Map<String, dynamic> ec(List<String> lines, {String? lemma, String? uk}) => {
  'word': [
    {
      'trs': [for (final l in lines) ecLine(l)],
      'return-phrase': ?lemma == null
          ? null
          : {
              'l': {'i': lemma},
            },
      'ukphone': ?uk,
    },
  ],
};

Map<String, dynamic> ee(Map<String, List<String>> byPart) => {
  'word': {
    'trs': [
      for (final MapEntry(:key, :value) in byPart.entries)
        {
          'pos': key,
          'tr': [
            for (final g in value)
              {
                'l': {'i': g},
              },
          ],
        },
    ],
  },
};

/// Youdao's answers for these words on 2026-12-13, cut down.
final coaches = <String, dynamic>{
  'ec': ec([
    'n. 教练；辅导教师；<英>长途汽车；<英>火车车厢（coach 的复数形式）',
    'v. 训练，指导（coach 的第三人称单数形式）',
  ], uk: 'ˈkəʊtʃɪz'),
  'collins_primary': {
    'words': {'word': 'coach'},
    'gramcat': [
      {
        'partofspeech': 'noun',
        'senses': [
          {
            'definition':
                'a comfortable bus that travels between cities or '
                'takes people  on long journeys',
            'word': '长途大巴；长途汽车',
          },
          {
            'definition': 'one of the sections of a train where people sit',
            'word': '（火车的）旅客车厢',
          },
          {
            'definition':
                'someone who is in charge of teaching a person or a '
                'sports team',
            'word': '教练',
            'examples': [
              {
                'example':
                    "She's the women's football coach at Durham "
                    'University.',
                'sense': {'word': '她是达勒姆大学女子足球队的教练。'},
              },
            ],
          },
          {
            'definition': 'a vehicle with four wheels that is pulled by horses',
            'word': '四轮大马车',
          },
        ],
      },
      {
        'partofspeech': 'verb',
        'senses': [
          {
            'definition':
                'to help someone to become better at a particular '
                'sport or skill',
            'word': '训练；指导',
          },
        ],
      },
    ],
  },
  'ee': ee({
    'n.': ['(sports) someone in charge of training an athlete or a team'],
  }),
};

final cyclers = <String, dynamic>{
  'ec': ec(['n. 周期计；骑机车者'], lemma: 'cycler', uk: 'ˈsaɪklə(r)'),
  'ee': ee({
    'abstract:': ['Cycler may refer to :'],
  }),
};

final tookOff = <String, dynamic>{
  'ec': ec([
    'v. （take off 的过去式）（飞机、火箭等）起飞；脱下，摘掉；（匆匆）离开，动身；（事业、产品、价格等）迅速成功，快速增长',
  ], lemma: 'took off'),
  'ee': ee({
    'n.': ['a departure; especially of airplanes'],
    'v.': ['leave', 'take away or remove'],
  }),
};

final perceived = <String, dynamic>{
  'ec': ec([
    'adj. 感知到的，察觉到的；感观的',
    'v. 感知，察觉；认为；领会（perceive 的过去式和过去分词）',
    'n. perceived value 感知价值，知觉价值；perceived quality 感知质量',
  ]),
  'collins_primary': {
    'words': {'word': 'perceive'},
    'gramcat': [
      {
        'partofspeech': 'verb',
        'senses': [
          {
            'definition':
                'to notice or realize something, especially when it '
                'is not obvious',
            'word': '注意到，觉察到（尤指不明显之物）',
          },
          {
            'definition': 'to think of something in a particular way',
            'word': '认为；将…视为',
          },
        ],
      },
    ],
  },
};

/// The offline dictionary tool/ecdict.py writes, for [records] (key, then
/// the record's fields).
Uint8List pack(List<List<String>> records) {
  records.sort((a, b) {
    final x = utf8.encode(a.first), y = utf8.encode(b.first);
    for (var i = 0; i < x.length && i < y.length; i++) {
      if (x[i] != y[i]) return x[i] - y[i];
    }
    return x.length - y.length;
  });
  final data = BytesBuilder();
  final offsets = <int>[0];
  for (final r in records) {
    data.add(utf8.encode(r.join('\t')));
    offsets.add(data.length);
  }
  final head = ByteData(8 + offsets.length * 4);
  head.setUint8(0, 0x45);
  head.setUint8(1, 0x43);
  head.setUint8(2, 0x44);
  head.setUint8(3, 0x31);
  head.setUint32(4, records.length, Endian.little);
  for (final (i, o) in offsets.indexed) {
    head.setUint32(8 + i * 4, o, Endian.little);
  }
  return (BytesBuilder()
        ..add(head.buffer.asUint8List())
        ..add(data.takeBytes()))
      .takeBytes();
}

/// Youdao's answers for Chinese words, cut down.
final touKao = <String, dynamic>{
  'newhh': {
    'dataList': [
      {
        'pinyin': 'tóukào',
        'cat': '动词',
        'sense': [
          {
            'def': ['投奔依靠'],
            'examples': ['<self>投靠</self>亲戚。'],
            'cat': '动词',
          },
        ],
        'word': '投靠',
      },
    ],
  },
  'wuguanghua': {
    'dataList': [
      {
        'trs': [
          {
            'tr': {'en': 'go and seek refuge with sb.', 'cn': '前去依靠别人'},
            'sents': [
              {
                'en': "go and seek refuge with a friend of one's father's",
                'cn': '投靠父亲的一个朋友',
              },
            ],
          },
          {
            'tr': {'en': 'give oneself up to; surrender to'},
          },
        ],
      },
    ],
  },
  'simple': {
    'word': [
      {'phone': 'tóu kào'},
    ],
  },
};

/// A character with two readings, one of its senses split in two.
final zhong = <String, dynamic>{
  'newhh': {
    'dataList': [
      {
        'pinyin': 'chónɡ',
        'sense': [
          {
            'def': ['重叠；重复'],
            'cat': '动词',
            'subsense': [
              {
                'def': ['层'],
                'examples': ['万<self>重</self>山'],
              },
            ],
          },
        ],
      },
      {
        'pinyin': 'zhòng',
        'sense': [
          {
            'def': ['重要'],
            'cat': '形容词',
            'style': '文',
          },
        ],
      },
    ],
  },
};

/// A word only the short Chinese-English list and the encyclopedia have.
final tShirt = <String, dynamic>{
  'ce': {
    'word': [
      {
        'trs': [
          {
            'tr': [
              {
                'l': {
                  'i': [
                    '',
                    {'#text': 'T-shirt', '@action': 'link'},
                  ],
                },
              },
            ],
          },
        ],
      },
    ],
  },
  'baike': {
    'summarys': [
      {'summary': 'T恤衫是T-shirt的音译名。 ', 'key': 'T恤'},
    ],
  },
  'simple': {
    'word': [
      {'phone': ''},
    ],
  },
};

/// MoeDict's answer for 東廠, cut down.
final dongChang = <String, dynamic>{
  'h': [
    {
      'b': 'ㄉㄨㄥ ㄔㄤˇ',
      'd': [
        {
          'f': '`明朝~`時~，`專~`由~`宦官~`掌理~`事務~`的~`特務~`機關~。',
          'q': ['《`明史~》：「`東廠~`之~`設~。」'],
          'type': '`名~',
        },
      ],
      'p': 'dōng chǎng',
    },
  ],
  't': '`東~`廠~',
  'translation': {
    'English': ['Eastern Depot'],
  },
};
