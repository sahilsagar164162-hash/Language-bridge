import 'package:flutter/material.dart';

@immutable
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.flag,
    this.rtl = false,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final String flag;
  final bool rtl;

  String get label =>
      nativeName.toLowerCase() == englishName.toLowerCase()
          ? nativeName
          : '$nativeName · $englishName';
}

/// Adding a language is one line here (+ a new .arb file if you want the
/// interface translated into it). Nothing else in the app is hard-coded to
/// English or Hindi.
const List<AppLanguage> kLanguages = [
  AppLanguage(code: 'en', englishName: 'English', nativeName: 'English', flag: '🇬🇧'),
  AppLanguage(code: 'hi', englishName: 'Hindi', nativeName: 'हिन्दी', flag: '🇮🇳'),
  AppLanguage(code: 'es', englishName: 'Spanish', nativeName: 'Español', flag: '🇪🇸'),
  AppLanguage(code: 'fr', englishName: 'French', nativeName: 'Français', flag: '🇫🇷'),
  AppLanguage(code: 'de', englishName: 'German', nativeName: 'Deutsch', flag: '🇩🇪'),
  AppLanguage(code: 'ar', englishName: 'Arabic', nativeName: 'العربية', flag: '🇸🇦', rtl: true),
  AppLanguage(code: 'ja', englishName: 'Japanese', nativeName: '日本語', flag: '🇯🇵'),
  AppLanguage(code: 'ko', englishName: 'Korean', nativeName: '한국어', flag: '🇰🇷'),
  AppLanguage(code: 'zh', englishName: 'Chinese', nativeName: '中文', flag: '🇨🇳'),
  AppLanguage(code: 'pt', englishName: 'Portuguese', nativeName: 'Português', flag: '🇵🇹'),
  AppLanguage(code: 'ru', englishName: 'Russian', nativeName: 'Русский', flag: '🇷🇺'),
  AppLanguage(code: 'ta', englishName: 'Tamil', nativeName: 'தமிழ்', flag: '🇮🇳'),
  AppLanguage(code: 'te', englishName: 'Telugu', nativeName: 'తెలుగు', flag: '🇮🇳'),
  AppLanguage(code: 'bn', englishName: 'Bengali', nativeName: 'বাংলা', flag: '🇧🇩'),
  AppLanguage(code: 'mr', englishName: 'Marathi', nativeName: 'मराठी', flag: '🇮🇳'),
  AppLanguage(code: 'ur', englishName: 'Urdu', nativeName: 'اردو', flag: '🇵🇰', rtl: true),
  AppLanguage(code: 'tr', englishName: 'Turkish', nativeName: 'Türkçe', flag: '🇹🇷'),
  AppLanguage(code: 'id', englishName: 'Indonesian', nativeName: 'Bahasa Indonesia', flag: '🇮🇩'),
  AppLanguage(code: 'vi', englishName: 'Vietnamese', nativeName: 'Tiếng Việt', flag: '🇻🇳'),
  AppLanguage(code: 'th', englishName: 'Thai', nativeName: 'ไทย', flag: '🇹🇭'),
  AppLanguage(code: 'it', englishName: 'Italian', nativeName: 'Italiano', flag: '🇮🇹'),
  AppLanguage(code: 'nl', englishName: 'Dutch', nativeName: 'Nederlands', flag: '🇳🇱'),
  AppLanguage(code: 'pl', englishName: 'Polish', nativeName: 'Polski', flag: '🇵🇱'),
  AppLanguage(code: 'fa', englishName: 'Persian', nativeName: 'فارسی', flag: '🇮🇷', rtl: true),
];

const AppLanguage kFallbackLanguage =
    AppLanguage(code: 'en', englishName: 'English', nativeName: 'English', flag: '🇬🇧');

AppLanguage languageByCode(String? code) => kLanguages.firstWhere(
      (l) => l.code == code,
      orElse: () => kFallbackLanguage,
    );

String languageName(String? code) => languageByCode(code).englishName;

/// Interface locales. Add a code here and an .arb file to translate the app.
const List<Locale> kSupportedLocales = [Locale('en'), Locale('hi')];

const List<String> kInterests = [
  'travel',
  'music',
  'movies',
  'food',
  'sports',
  'books',
  'gaming',
  'art',
  'tech',
  'nature',
  'fashion',
  'fitness',
  'photography',
  'cooking',
  'history',
  'science',
];

const Map<String, String> kInterestEmoji = {
  'travel': '✈️',
  'music': '🎧',
  'movies': '🎬',
  'food': '🍜',
  'sports': '⚽',
  'books': '📚',
  'gaming': '🎮',
  'art': '🎨',
  'tech': '💻',
  'nature': '🌿',
  'fashion': '👗',
  'fitness': '🏋️',
  'photography': '📷',
  'cooking': '🍳',
  'history': '🏛️',
  'science': '🔬',
};

const List<String> kGoals = ['friends', 'travel', 'work', 'culture', 'family'];

const Map<String, String> kGoalEmoji = {
  'friends': '🤝',
  'travel': '🌍',
  'work': '💼',
  'culture': '🎭',
  'family': '🏡',
};
