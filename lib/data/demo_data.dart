import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';

// ---------------------------------------------------------------------------
// Demo partners
// ---------------------------------------------------------------------------

class _Seed {
  const _Seed({
    required this.id,
    required this.name,
    required this.avatar,
    required this.interests,
    required this.levelShift,
    required this.online,
    required this.tz,
    required this.window,
    required this.bio,
    required this.rating,
  });
  final String id;
  final String name;
  final String avatar;
  final List<String> interests;
  final int levelShift;
  final bool online;
  final int tz;
  final String window;
  final String bio;
  final double rating;
}

const List<_Seed> _seeds = [
  _Seed(
    id: 'p_aanya',
    name: 'Aanya',
    avatar: '🦋',
    interests: ['travel', 'movies', 'food'],
    levelShift: 0,
    online: true,
    tz: 330,
    window: 'Evenings',
    bio: 'Chai, indie films and long walks. I will teach you the words nobody puts in textbooks.',
    rating: 4.9,
  ),
  _Seed(
    id: 'p_kabir',
    name: 'Kabir',
    avatar: '🦊',
    interests: ['music', 'food', 'gaming'],
    levelShift: -1,
    online: true,
    tz: 330,
    window: 'Late nights',
    bio: 'Playlist collector. We can trade one song and one new word every day.',
    rating: 4.7,
  ),
  _Seed(
    id: 'p_sofia',
    name: 'Sofía',
    avatar: '🌻',
    interests: ['travel', 'photography', 'nature'],
    levelShift: 1,
    online: true,
    tz: 60,
    window: 'Afternoons',
    bio: 'Photographer, terrible cook, enthusiastic language partner.',
    rating: 4.8,
  ),
  _Seed(
    id: 'p_haruto',
    name: 'Haruto',
    avatar: '🐼',
    interests: ['tech', 'gaming', 'science'],
    levelShift: 0,
    online: false,
    tz: 540,
    window: 'Mornings',
    bio: 'Software person by day, language nerd by night. Ask me about robots.',
    rating: 4.9,
  ),
  _Seed(
    id: 'p_noor',
    name: 'Noor',
    avatar: '🌙',
    interests: ['books', 'history', 'art'],
    levelShift: 0,
    online: true,
    tz: 240,
    window: 'Evenings',
    bio: 'Poetry, old buildings and strong coffee. Tell me a story from your city.',
    rating: 5.0,
  ),
  _Seed(
    id: 'p_lea',
    name: 'Léa',
    avatar: '🎨',
    interests: ['art', 'fashion', 'cooking'],
    levelShift: 1,
    online: false,
    tz: 60,
    window: 'Weekends',
    bio: 'Illustrator. I will happily describe a whole museum to you in simple words.',
    rating: 4.6,
  ),
  _Seed(
    id: 'p_diego',
    name: 'Diego',
    avatar: '⚽',
    interests: ['sports', 'fitness', 'music'],
    levelShift: -1,
    online: false,
    tz: -360,
    window: 'Mornings',
    bio: 'Football coach. Patient with beginners, ruthless with grammar games.',
    rating: 4.7,
  ),
  _Seed(
    id: 'p_mei',
    name: 'Mei',
    avatar: '🍜',
    interests: ['cooking', 'nature', 'travel'],
    levelShift: 0,
    online: true,
    tz: 480,
    window: 'Evenings',
    bio: 'I cook, you talk. Deal? I love learning about everyday life in other countries.',
    rating: 4.8,
  ),
];

/// Builds demo people whose native language is what the user is learning.
/// Replace this with a Firestore query when you connect Firebase.
List<Partner> generatePartners(UserProfile me) {
  final native = me.learningLang == me.nativeLang
      ? (me.nativeLang == 'en' ? 'hi' : 'en')
      : me.nativeLang;

  return _seeds.map((s) {
    final lvl = (me.level.index + s.levelShift).clamp(0, 5);
    return Partner(
      id: s.id,
      name: s.name,
      avatar: s.avatar,
      nativeLang: me.learningLang,
      learningLang: native,
      level: CefrLevel.values[lvl],
      interests: s.interests,
      goal: me.goal,
      timezone: _tzLabel(s.tz),
      online: s.online,
      bio: s.bio,
      activeWindow: '${s.window} · ${_tzLabel(s.tz)}',
      utcOffsetMinutes: s.tz,
      rating: s.rating,
    );
  }).toList();
}

String _tzLabel(int minutes) {
  final sign = minutes < 0 ? '-' : '+';
  final abs = minutes.abs();
  final h = abs ~/ 60;
  final m = abs % 60;
  return 'GMT$sign$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
}

// ---------------------------------------------------------------------------
// Topic cards
// ---------------------------------------------------------------------------

const List<TopicCard> kTopicCards = [
  TopicCard(
    id: 'trip',
    emoji: '✈️',
    color: Color(0xFFFF6B5B),
    level: CefrLevel.a2,
    title: LocalizedText(
      en: 'A trip that changed you',
      hi: 'एक यात्रा जिसने आपको बदला',
    ),
    prompt: LocalizedText(
      en: 'Describe one trip you still think about. Where did you go, and what surprised you most?',
      hi: 'एक यात्रा के बारे में बताइए जो आपको अब भी याद है। आप कहाँ गए, और किस बात ने आपको सबसे ज़्यादा चौंकाया?',
    ),
  ),
  TopicCard(
    id: 'food',
    emoji: '🍜',
    color: Color(0xFFFFB020),
    level: CefrLevel.a1,
    title: LocalizedText(
      en: 'Cook this for me',
      hi: 'मेरे लिए यह बनाइए',
    ),
    prompt: LocalizedText(
      en: 'Teach me how to make your favourite dish, step by step. Use simple words.',
      hi: 'मुझे अपनी पसंदीदा डिश बनाना सिखाइए, एक-एक कदम। आसान शब्दों में।',
    ),
  ),
  TopicCard(
    id: 'culture',
    emoji: '🎭',
    color: Color(0xFF8B6BFF),
    level: CefrLevel.b1,
    title: LocalizedText(
      en: 'A tradition worth stealing',
      hi: 'अपनाने लायक परंपरा',
    ),
    prompt: LocalizedText(
      en: 'What is one tradition from your country you would love a foreigner to experience?',
      hi: 'आपके देश की कौन-सी परंपरा आप चाहेंगे कि कोई विदेशी भी अनुभव करे?',
    ),
  ),
  TopicCard(
    id: 'work',
    emoji: '💼',
    color: Color(0xFF4A6BFF),
    level: CefrLevel.b1,
    title: LocalizedText(
      en: 'The job you would do for free',
      hi: 'वह काम जो आप मुफ़्त में करें',
    ),
    prompt: LocalizedText(
      en: 'If money did not matter, what would you spend your days doing? Why?',
      hi: 'अगर पैसे मायने न रखते, तो आप अपने दिन किस काम में बिताते? क्यों?',
    ),
  ),
  TopicCard(
    id: 'sunday',
    emoji: '☀️',
    color: Color(0xFF10B5A5),
    level: CefrLevel.a2,
    title: LocalizedText(
      en: 'Your perfect Sunday',
      hi: 'आपका बेहतरीन रविवार',
    ),
    prompt: LocalizedText(
      en: 'Walk me through your ideal Sunday, from morning to night.',
      hi: 'अपना आदर्श रविवार सुबह से रात तक बताइए।',
    ),
  ),
  TopicCard(
    id: 'song',
    emoji: '🎧',
    color: Color(0xFFFF3E8A),
    level: CefrLevel.a1,
    title: LocalizedText(
      en: 'A song on repeat',
      hi: 'बार-बार सुनने वाला गाना',
    ),
    prompt: LocalizedText(
      en: 'Which song are you playing on repeat right now? What is it about?',
      hi: 'अभी आप कौन-सा गाना बार-बार सुन रहे हैं? वह किस बारे में है?',
    ),
  ),
];

// ---------------------------------------------------------------------------
// Lessons / flashcards / quiz / pronunciation
// ---------------------------------------------------------------------------

bool _isHindiTarget(String learningLang) => learningLang == 'hi';

List<Lesson> lessonsFor(String learningLang) {
  final hi = _isHindiTarget(learningLang);
  return [
    Lesson(
      id: 'l_greet',
      emoji: '👋',
      level: CefrLevel.a1,
      minutes: 5,
      xp: 20,
      title: LocalizedText(
        en: hi ? 'Greetings that open doors' : 'Say hello like a local',
        hi: hi ? 'अभिवादन जो दरवाज़े खोलें' : 'स्थानीय की तरह नमस्ते कहें',
      ),
      description: LocalizedText(
        en: 'Hello, how are you, nice to meet you — and how to answer.',
        hi: 'नमस्ते, आप कैसे हैं, आपसे मिलकर खुशी हुई — और जवाब कैसे दें।',
      ),
      phrases: hi
          ? const [
              LessonPhrase(target: 'नमस्ते!', roman: 'Namaste!', native: 'Hello!'),
              LessonPhrase(target: 'आप कैसे हैं?', roman: 'Aap kaise hain?', native: 'How are you?'),
              LessonPhrase(target: 'मैं ठीक हूँ, धन्यवाद।', roman: 'Main theek hoon, dhanyavaad.', native: 'I am fine, thank you.'),
              LessonPhrase(target: 'आपसे मिलकर खुशी हुई।', roman: 'Aapse milkar khushi hui.', native: 'Nice to meet you.'),
            ]
          : const [
              LessonPhrase(target: 'Hello!', roman: '', native: 'नमस्ते!'),
              LessonPhrase(target: 'How are you?', roman: '', native: 'आप कैसे हैं?'),
              LessonPhrase(target: 'I am fine, thank you.', roman: '', native: 'मैं ठीक हूँ, धन्यवाद।'),
              LessonPhrase(target: 'Nice to meet you.', roman: '', native: 'आपसे मिलकर खुशी हुई।'),
            ],
    ),
    Lesson(
      id: 'l_food',
      emoji: '🍽️',
      level: CefrLevel.a2,
      minutes: 7,
      xp: 25,
      title: LocalizedText(
        en: 'Order food with confidence',
        hi: 'आत्मविश्वास से खाना ऑर्डर करें',
      ),
      description: LocalizedText(
        en: 'Ask for a table, order a dish and say it was delicious.',
        hi: 'मेज़ माँगें, खाना ऑर्डर करें और कहें कि बहुत स्वादिष्ट था।',
      ),
      phrases: hi
          ? const [
              LessonPhrase(target: 'एक मेज़ चाहिए, कृपया।', roman: 'Ek mez chahiye, kripya.', native: 'A table, please.'),
              LessonPhrase(target: 'यह क्या है?', roman: 'Yah kya hai?', native: 'What is this?'),
              LessonPhrase(target: 'मुझे यह पसंद है।', roman: 'Mujhe yah pasand hai.', native: 'I like this.'),
              LessonPhrase(target: 'बहुत स्वादिष्ट था!', roman: 'Bahut swadisht tha!', native: 'It was delicious!'),
            ]
          : const [
              LessonPhrase(target: 'A table for two, please.', roman: '', native: 'दो लोगों के लिए मेज़, कृपया।'),
              LessonPhrase(target: 'What do you recommend?', roman: '', native: 'आप क्या सुझाएँगे?'),
              LessonPhrase(target: 'I would like this, please.', roman: '', native: 'मुझे यह चाहिए, कृपया।'),
              LessonPhrase(target: 'It was delicious!', roman: '', native: 'बहुत स्वादिष्ट था!'),
            ],
    ),
    Lesson(
      id: 'l_travel',
      emoji: '🚕',
      level: CefrLevel.a2,
      minutes: 8,
      xp: 30,
      title: LocalizedText(
        en: 'Getting around town',
        hi: 'शहर में घूमना',
      ),
      description: LocalizedText(
        en: 'Ask directions, take a taxi and find the train station.',
        hi: 'रास्ता पूछें, टैक्सी लें और स्टेशन खोजें।',
      ),
      phrases: hi
          ? const [
              LessonPhrase(target: 'स्टेशन कहाँ है?', roman: 'Station kahan hai?', native: 'Where is the station?'),
              LessonPhrase(target: 'कितना दूर है?', roman: 'Kitna door hai?', native: 'How far is it?'),
              LessonPhrase(target: 'बाएँ मुड़िए।', roman: 'Baayein mudiye.', native: 'Turn left.'),
              LessonPhrase(target: 'मुझे यहाँ उतार दीजिए।', roman: 'Mujhe yahan utaar dijiye.', native: 'Drop me here, please.'),
            ]
          : const [
              LessonPhrase(target: 'Where is the station?', roman: '', native: 'स्टेशन कहाँ है?'),
              LessonPhrase(target: 'How far is it?', roman: '', native: 'कितना दूर है?'),
              LessonPhrase(target: 'Turn left.', roman: '', native: 'बाएँ मुड़िए।'),
              LessonPhrase(target: 'Drop me here, please.', roman: '', native: 'मुझे यहाँ उतार दीजिए।'),
            ],
    ),
    Lesson(
      id: 'l_smalltalk',
      emoji: '💬',
      level: CefrLevel.b1,
      minutes: 10,
      xp: 35,
      title: LocalizedText(
        en: 'Small talk that flows',
        hi: 'बहती हुई हल्की बातचीत',
      ),
      description: LocalizedText(
        en: 'Keep a conversation alive with follow-up questions.',
        hi: 'आगे के सवालों से बातचीत जारी रखें।',
      ),
      phrases: hi
          ? const [
              LessonPhrase(target: 'आपका सप्ताहांत कैसा रहा?', roman: 'Aapka saptaahant kaisa raha?', native: 'How was your weekend?'),
              LessonPhrase(target: 'वह कितना दिलचस्प है!', roman: 'Vah kitna dilchasp hai!', native: 'That is so interesting!'),
              LessonPhrase(target: 'आपको क्या पसंद है?', roman: 'Aapko kya pasand hai?', native: 'What do you like?'),
              LessonPhrase(target: 'मुझे इस बारे में और जानना है।', roman: 'Mujhe is baare mein aur jaanna hai.', native: 'I want to know more about this.'),
            ]
          : const [
              LessonPhrase(target: 'How was your weekend?', roman: '', native: 'आपका सप्ताहांत कैसा रहा?'),
              LessonPhrase(target: 'That is so interesting!', roman: '', native: 'वह कितना दिलचस्प है!'),
              LessonPhrase(target: 'Tell me more about that.', roman: '', native: 'इसके बारे में और बताइए।'),
              LessonPhrase(target: 'What do you like about it?', roman: '', native: 'आपको इसमें क्या पसंद है?'),
            ],
    ),
  ];
}

const _pairs = <List<String>>[
  ['Hello', 'नमस्ते', 'namaste'],
  ['Thank you', 'धन्यवाद', 'dhanyavaad'],
  ['Water', 'पानी', 'paani'],
  ['Food', 'खाना', 'khaana'],
  ['Friend', 'दोस्त', 'dost'],
  ['Beautiful', 'सुंदर', 'sundar'],
  ['See you tomorrow', 'कल मिलते हैं', 'kal milte hain'],
  ['I am learning', 'मैं सीख रहा हूँ', 'main seekh raha hoon'],
];

List<Flashcard> flashcardsFor(String learningLang) {
  final hi = _isHindiTarget(learningLang);
  return [
    for (var i = 0; i < _pairs.length; i++)
      Flashcard(
        id: 'f_$i',
        front: hi ? _pairs[i][1] : _pairs[i][0],
        back: hi ? _pairs[i][0] : _pairs[i][1],
        roman: hi ? _pairs[i][2] : '',
        example: hi
            ? '${_pairs[i][1]} — ${_pairs[i][0]}'
            : '${_pairs[i][0]} — ${_pairs[i][1]}',
      ),
  ];
}

List<QuizQuestion> quizFor(String learningLang) {
  final hi = _isHindiTarget(learningLang);
  if (hi) {
    return const [
      QuizQuestion(
        prompt: "What does 'नमस्ते' mean?",
        options: ['Goodbye', 'Hello', 'Thank you', 'Sorry'],
        correctIndex: 1,
        note: "'नमस्ते' (namaste) is a respectful hello.",
      ),
      QuizQuestion(
        prompt: "How do you say 'Thank you' in Hindi?",
        options: ['धन्यवाद', 'पानी', 'दोस्त', 'कल'],
        correctIndex: 0,
        note: "'धन्यवाद' (dhanyavaad) is thank you.",
      ),
      QuizQuestion(
        prompt: "What is 'पानी'?",
        options: ['Food', 'Water', 'Friend', 'House'],
        correctIndex: 1,
        note: "'पानी' (paani) means water.",
      ),
      QuizQuestion(
        prompt: "Which word means 'friend'?",
        options: ['खाना', 'सुंदर', 'दोस्त', 'कल'],
        correctIndex: 2,
        note: "'दोस्त' (dost) means friend.",
      ),
      QuizQuestion(
        prompt: "Complete: 'कल ___ हैं' (See you tomorrow).",
        options: ['खाते', 'मिलते', 'सोते', 'पीते'],
        correctIndex: 1,
        note: "'कल मिलते हैं' — see you tomorrow.",
      ),
    ];
  }
  return const [
    QuizQuestion(
      prompt: "How do you say 'Hello' in Hindi?",
      options: ['नमस्ते', 'धन्यवाद', 'पानी', 'दोस्त'],
      correctIndex: 0,
      note: "'नमस्ते' (namaste) means hello.",
    ),
    QuizQuestion(
      prompt: "What does 'धन्यवाद' mean?",
      options: ['Hello', 'Thank you', 'Water', 'Food'],
      correctIndex: 1,
      note: "'धन्यवाद' (dhanyavaad) means thank you.",
    ),
    QuizQuestion(
      prompt: "Which Hindi word means 'water'?",
      options: ['खाना', 'पानी', 'दोस्त', 'सुंदर'],
      correctIndex: 1,
      note: "'पानी' (paani) means water.",
    ),
    QuizQuestion(
      prompt: "What does 'दोस्त' mean?",
      options: ['Food', 'Friend', 'Beautiful', 'Tomorrow'],
      correctIndex: 1,
      note: "'दोस्त' (dost) means friend.",
    ),
    QuizQuestion(
      prompt: "Which phrase means 'See you tomorrow'?",
      options: ['मैं सीख रहा हूँ', 'कल मिलते हैं', 'बहुत स्वादिष्ट', 'आप कैसे हैं'],
      correctIndex: 1,
      note: "'कल मिलते हैं' (kal milte hain) — see you tomorrow.",
    ),
  ];
}

class PronunciationPhrase {
  const PronunciationPhrase({
    required this.target,
    required this.roman,
    required this.meaning,
  });
  final String target;
  final String roman;
  final String meaning;
}

List<PronunciationPhrase> pronunciationFor(String learningLang) {
  if (_isHindiTarget(learningLang)) {
    return const [
      PronunciationPhrase(
        target: 'नमस्ते, आप कैसे हैं?',
        roman: 'Namaste, aap kaise hain?',
        meaning: 'Hello, how are you?',
      ),
      PronunciationPhrase(
        target: 'मुझे हिन्दी सीखना पसंद है।',
        roman: 'Mujhe Hindi seekhna pasand hai.',
        meaning: 'I like learning Hindi.',
      ),
      PronunciationPhrase(
        target: 'थोड़ा धीरे बोलिए, कृपया।',
        roman: 'Thoda dheere boliye, kripya.',
        meaning: 'Please speak a little slowly.',
      ),
    ];
  }
  return const [
    PronunciationPhrase(
      target: 'Hello, how are you?',
      roman: '',
      meaning: 'नमस्ते, आप कैसे हैं?',
    ),
    PronunciationPhrase(
      target: 'I really enjoy learning languages.',
      roman: '',
      meaning: 'मुझे भाषाएँ सीखना बहुत पसंद है।',
    ),
    PronunciationPhrase(
      target: 'Could you say that a little slower?',
      roman: '',
      meaning: 'क्या आप इसे थोड़ा धीरे कह सकते हैं?',
    ),
  ];
}

// ---------------------------------------------------------------------------
// Demo chat replies
// ---------------------------------------------------------------------------

class DemoReply {
  const DemoReply({required this.text, this.correction});
  final String text;
  final String? correction;
}

const Map<String, List<String>> _replyBank = {
  'en': [
    'That sounds lovely! What made it special for you?',
    'Ooh, tell me more — I am curious now.',
    'I did not know that! How do you say it in your language?',
    'Ha! I have a similar story. Want to hear it?',
    'Nice. And what would you do differently next time?',
    'You are explaining that really well. Keep going!',
  ],
  'hi': [
    'अरे वाह, बहुत अच्छा! (Are wah, bahut achha!)',
    'यह तो मज़ेदार है। और आगे क्या हुआ? (Yah to mazedaar hai. Aur aage kya hua?)',
    'सच में? मुझे नहीं पता था! (Sach mein? Mujhe nahi pata tha!)',
    'आप बहुत अच्छा समझा रहे हैं। (Aap bahut achha samjha rahe hain.)',
    'मुझे आपकी बात पसंद आई। अपनी भाषा में इसे कैसे कहेंगे? (Mujhe aapki baat pasand aayi. Apni bhasha mein ise kaise kahenge?)',
  ],
  'es': [
    '¡Qué interesante! ¿Y qué pasó después?',
    '¡Me encanta! Cuéntame más.',
    'No lo sabía. ¿Cómo se dice en tu idioma?',
  ],
  'fr': [
    "C'est très intéressant ! Et ensuite ?",
    "J'adore. Raconte-moi encore.",
    "Je ne savais pas. Comment dit-on chez toi ?",
  ],
  'ja': [
    'とても面白いですね！それで？',
    'いいですね。もっと聞かせてください。',
    '知りませんでした。あなたの言葉では何と言いますか？',
  ],
};

const Map<String, List<String>> _corrections = {
  'en': [
    'Small tip: say “I went” instead of “I go” for the past.',
    'Tiny fix: “He is” — not “He are”.',
    'You can also say “I would love to” — it sounds warmer.',
  ],
  'hi': [
    'छोटा सुधार: “मैं गया था” कहें, “मैं गया” नहीं। (Chhota sudhaar: “main gaya tha”.)',
    'छोटा सुधार: “आप कैसे हैं?” में “आप” का प्रयोग विनम्र है।',
    'अच्छा प्रयास! “मुझे पानी चाहिए” — “मैं पानी चाहिए” नहीं।',
  ],
  'es': ['Pequeño consejo: “me gusta” es más natural que “yo gusto”.'],
  'fr': ['Petit conseil : on dit « je suis allé », pas « je ai allé ».'],
  'ja': ['小さなヒント：「行きました」が自然です。'],
};

DemoReply demoReplyFor({
  required String learningLang,
  required int turn,
  required String lastUserMessage,
  String? topic,
}) {
  final bank = _replyBank[learningLang] ?? _replyBank['en']!;
  var text = bank[turn % bank.length];
  if (topic != null && topic.isNotEmpty) {
    text = '$text\n\n$topic';
  }
  String? correction;
  final fixes = _corrections[learningLang];
  if (fixes != null && turn > 0 && turn % 3 == 0) {
    correction = fixes[turn % fixes.length];
  }
  return DemoReply(text: text, correction: correction);
}

/// Small offline phrasebook used when the AI backend is not running.
const Map<String, Map<String, String>> _miniDict = {
  'en': {
    'नमस्ते': 'Hello',
    'धन्यवाद': 'Thank you',
    'पानी': 'Water',
    'खाना': 'Food',
    'दोस्त': 'Friend',
    'सुंदर': 'Beautiful',
    'कल मिलते हैं': 'See you tomorrow',
    'आप कैसे हैं': 'How are you?',
    'मैं ठीक हूँ': 'I am fine',
    'मुझे पसंद है': 'I like it',
  },
  'hi': {
    'hello': 'नमस्ते',
    'thank you': 'धन्यवाद',
    'water': 'पानी',
    'food': 'खाना',
    'friend': 'दोस्त',
    'beautiful': 'सुंदर',
    'see you tomorrow': 'कल मिलते हैं',
    'how are you': 'आप कैसे हैं?',
    'i am fine': 'मैं ठीक हूँ',
    'i like it': 'मुझे पसंद है',
  },
};

String? miniTranslate(String text, String targetLang) {
  final t = text.trim().toLowerCase();
  final table = _miniDict[targetLang];
  if (table == null) return null;
  for (final entry in table.entries) {
    if (t.contains(entry.key.toLowerCase())) return entry.value;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Badges
// ---------------------------------------------------------------------------

const List<BadgeDef> kBadges = [
  BadgeDef(
    id: 'b_first_lesson',
    emoji: '🌱',
    title: LocalizedText(en: 'First step', hi: 'पहला कदम'),
    requirement: LocalizedText(
      en: 'Complete your first lesson',
      hi: 'अपना पहला पाठ पूरा करें',
    ),
  ),
  BadgeDef(
    id: 'b_streak3',
    emoji: '🔥',
    title: LocalizedText(en: 'On a roll', hi: 'लय में'),
    requirement: LocalizedText(en: '3-day streak', hi: '3 दिन की स्ट्रीक'),
  ),
  BadgeDef(
    id: 'b_xp100',
    emoji: '📚',
    title: LocalizedText(en: 'Word collector', hi: 'शब्द संग्राहक'),
    requirement: LocalizedText(en: 'Earn 100 XP', hi: '100 XP कमाएँ'),
  ),
  BadgeDef(
    id: 'b_ai',
    emoji: '✨',
    title: LocalizedText(en: 'Curious mind', hi: 'जिज्ञासु मन'),
    requirement: LocalizedText(en: 'Chat with Mira', hi: 'मीरा से चैट करें'),
  ),
  BadgeDef(
    id: 'b_match',
    emoji: '🌍',
    title: LocalizedText(en: 'Hello, world', hi: 'नमस्ते, दुनिया'),
    requirement: LocalizedText(en: 'Start your first chat', hi: 'अपनी पहली चैट शुरू करें'),
  ),
];

// ---------------------------------------------------------------------------
// Classroom phrases for the word game / role-play
// ---------------------------------------------------------------------------

const List<String> kWordGameWords = [
  'airport',
  'mango',
  'rain',
  'bicycle',
  'grandmother',
  'festival',
  'mirror',
  'train',
  'spoon',
  'mountain',
];

const List<String> kRolePlayScenes = ['travel', 'shopping', 'interview'];

String randomFrom(List<String> list, [Random? rng]) =>
    list[(rng ?? Random()).nextInt(list.length)];
