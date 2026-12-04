// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BhashaBridge';

  @override
  String get appTagline => 'Learn together. Teach back.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get today => 'Today';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String xpShort(int count) {
    return '$count XP';
  }

  @override
  String levelShort(String level) {
    return 'Level $level';
  }

  @override
  String get search => 'Search';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get optional => 'Optional';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get demoMode => 'Demo mode';

  @override
  String get demoModeBody =>
      'You are exploring local demo data. Connect Firebase to match with real people.';

  @override
  String get comingSoonBody =>
      'This part is designed and arrives in the next milestone.';

  @override
  String get noInternet => 'No internet connection.';

  @override
  String get welcomeTitle => 'Learn together. Teach back.';

  @override
  String get welcomeSubtitle =>
      'BhashaBridge pairs you with native speakers who want to learn your language — and you learn theirs. Free, friendly, for adults 18+.';

  @override
  String get ageCheckbox => 'I am 18 or older';

  @override
  String get termsCheckbox => 'I agree to the Terms and Privacy Policy';

  @override
  String get ageError => 'You must be 18 or older to use BhashaBridge.';

  @override
  String get termsError => 'Please accept the Terms and Privacy Policy.';

  @override
  String get getStarted => 'Get started';

  @override
  String get nativeTitle => 'What do you speak natively?';

  @override
  String get nativeSubtitle => 'Pick the language you can help others learn.';

  @override
  String get learningTitle => 'What do you want to learn?';

  @override
  String get learningSubtitle => 'You can add more languages later.';

  @override
  String levelTitle(String language) {
    return 'How comfortable are you in $language?';
  }

  @override
  String get levelSubtitle =>
      'We use this to find the right practice partners.';

  @override
  String get levelA1 => 'Beginner';

  @override
  String get levelA2 => 'Elementary';

  @override
  String get levelB1 => 'Intermediate';

  @override
  String get levelB2 => 'Upper intermediate';

  @override
  String get levelC1 => 'Advanced';

  @override
  String get levelC2 => 'Proficient';

  @override
  String get interestsTitle => 'What are you into?';

  @override
  String get interestsSubtitle =>
      'Choose at least two. Shared interests make conversations flow.';

  @override
  String get interestsHint => 'Pick 2–5 interests';

  @override
  String get goalTitle => 'Why are you learning?';

  @override
  String get goalSubtitle => 'Your partner can tailor the practice.';

  @override
  String get timezoneTitle => 'Where in the world are you?';

  @override
  String get timezoneSubtitle => 'We use your time zone to match active hours.';

  @override
  String get timezoneAuto => 'Detected time zone';

  @override
  String get profileSetupTitle => 'Make it yours';

  @override
  String get profileSetupSubtitle =>
      'A name and a friendly face are all you need.';

  @override
  String get nameLabel => 'Display name';

  @override
  String get nameHint => 'e.g. Aanya';

  @override
  String get bioLabel => 'A line about you';

  @override
  String get bioHint => 'I love chai, films and bad jokes.';

  @override
  String get chooseAvatar => 'Choose an avatar';

  @override
  String get finishSetup => 'Find my first partner';

  @override
  String get languageSameError =>
      'Pick a language different from your native language.';

  @override
  String get nameError => 'Please enter a name with at least 2 letters.';

  @override
  String get interestTravel => 'Travel';

  @override
  String get interestMusic => 'Music';

  @override
  String get interestMovies => 'Movies';

  @override
  String get interestFood => 'Food';

  @override
  String get interestSports => 'Sports';

  @override
  String get interestBooks => 'Books';

  @override
  String get interestGaming => 'Gaming';

  @override
  String get interestArt => 'Art';

  @override
  String get interestTech => 'Tech';

  @override
  String get interestNature => 'Nature';

  @override
  String get interestFashion => 'Fashion';

  @override
  String get interestFitness => 'Fitness';

  @override
  String get interestPhotography => 'Photography';

  @override
  String get interestCooking => 'Cooking';

  @override
  String get interestHistory => 'History';

  @override
  String get interestScience => 'Science';

  @override
  String get goalFriends => 'Make friends';

  @override
  String get goalTravel => 'Travel';

  @override
  String get goalWork => 'Work';

  @override
  String get goalCulture => 'Culture';

  @override
  String get goalFamily => 'Family';

  @override
  String get navHome => 'Home';

  @override
  String get navMatch => 'Match';

  @override
  String get navLearn => 'Learn';

  @override
  String get navTutor => 'AI Tutor';

  @override
  String get navProfile => 'Profile';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeSubtitle => 'Ready for a little language magic?';

  @override
  String get streakLabel => 'day streak';

  @override
  String get xpLabel => 'XP';

  @override
  String get levelLabel => 'Level';

  @override
  String get matchCtaTitle => 'Find someone to talk to';

  @override
  String get matchCtaSubtitle =>
      'Native speakers learning your language are online.';

  @override
  String get findPartner => 'Find a partner';

  @override
  String get onlineNow => 'Online now';

  @override
  String get seeAll => 'See all';

  @override
  String get demoLabel => 'Demo partners';

  @override
  String get todaysTopic => 'Today\'s topic';

  @override
  String get aiTutorTitle => 'Practice with Mira';

  @override
  String get aiTutorSubtitle =>
      'Your AI tutor for conversation, grammar and role-play.';

  @override
  String get practiceNow => 'Practice now';

  @override
  String get learningPath => 'Your learning path';

  @override
  String get continueLearning => 'Continue learning';

  @override
  String get matchTitle => 'Find your language buddy';

  @override
  String get matchSubtitle =>
      'Matched by languages, level, interests and active hours.';

  @override
  String get searching => 'Listening for partners…';

  @override
  String get searchingSubtitle =>
      'Checking who is online and speaks your language.';

  @override
  String partnersFound(int count) {
    return '$count partners found';
  }

  @override
  String get noPartnersTitle => 'No one is online right now';

  @override
  String get noPartnersBody =>
      'Practice with Mira, your AI tutor, until a partner comes online.';

  @override
  String get practiceWithAi => 'Practice with AI instead';

  @override
  String get filterOnline => 'Online only';

  @override
  String get filterLevel => 'Level';

  @override
  String get filterInterests => 'Interests';

  @override
  String get filters => 'Filters';

  @override
  String get resetFilters => 'Reset';

  @override
  String get allLevels => 'All levels';

  @override
  String get anyInterest => 'Any interest';

  @override
  String matchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get startChat => 'Start chat';

  @override
  String get sayHi => 'Say hi';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get matchReasonPair => 'Perfect language pair';

  @override
  String get matchReasonInterests => 'Shared interests';

  @override
  String get matchReasonLevel => 'Similar level';

  @override
  String get matchReasonTimezone => 'Active at similar hours';

  @override
  String chatInputHint(String language) {
    return 'Write in $language…';
  }

  @override
  String get voiceNoteTitle => 'Voice note';

  @override
  String get recordingHint => 'Recording… tap to stop';

  @override
  String get tapToStop => 'Tap to stop';

  @override
  String get send => 'Send';

  @override
  String get translate => 'Translate';

  @override
  String get translating => 'Translating…';

  @override
  String get translationLabel => 'Translation';

  @override
  String get correctSentence => 'Correct my sentence';

  @override
  String get correctionLabel => 'Correction';

  @override
  String get askTutor => 'Ask the AI tutor';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get report => 'Report';

  @override
  String get block => 'Block';

  @override
  String get clearChat => 'Clear chat';

  @override
  String get clearChatConfirm => 'Delete all messages in this chat?';

  @override
  String get timerTitle => 'Speaking time';

  @override
  String get timerSubtitle => 'Try to split the time evenly.';

  @override
  String myTurnLabel(String language) {
    return 'Your $language';
  }

  @override
  String theirTurnLabel(String language) {
    return 'Their $language';
  }

  @override
  String get startTimer => 'Start timer';

  @override
  String get pauseTimer => 'Pause';

  @override
  String get splitEven => 'Balanced';

  @override
  String get topicCardsTitle => 'Topic cards';

  @override
  String get drawCard => 'Draw another';

  @override
  String get rolePlayTitle => 'Role-play';

  @override
  String get rolePlaySubtitle => 'Act out a real-life scene together.';

  @override
  String get wordGameTitle => 'Word game';

  @override
  String get wordGameSubtitle => 'Describe a word without saying it.';

  @override
  String get cultureTitle => 'Culture challenge';

  @override
  String get cultureSubtitle => 'Swap one tradition from your country.';

  @override
  String get thinkOfWord => 'Think of a word';

  @override
  String guessPrompt(String language) {
    return 'Describe it in $language — don\'t say the word!';
  }

  @override
  String get newWord => 'New word';

  @override
  String get reportTitle => 'Report this person';

  @override
  String get reportSubtitle => 'Reports are private. Our team reviews them.';

  @override
  String get reportHarassment => 'Harassment or hate';

  @override
  String get reportSpam => 'Spam or scam';

  @override
  String get reportMinor => 'Under 18 / safety risk';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportSent => 'Thanks — we received your report.';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody =>
      'They won\'t be able to message you or see your profile.';

  @override
  String get userBlocked => 'Blocked';

  @override
  String chatEmptyHint(String language) {
    return 'Say hello in $language 👋';
  }

  @override
  String get typing => 'typing…';

  @override
  String get demoPartnerNote =>
      'Demo partner: replies are simulated until you connect Firebase.';

  @override
  String get voiceDemoNote =>
      'Voice notes are a UI demo for now — recording arrives in the next build.';

  @override
  String get callAudio => 'Audio call';

  @override
  String get callVideo => 'Video call';

  @override
  String get callsComingSoon =>
      'Calls need both people to accept. This arrives after the MVP.';

  @override
  String get recordingConsent =>
      'Nobody can record a call without everyone\'s consent.';

  @override
  String get safetyNotice =>
      'Keep private details private. Report anything uncomfortable.';

  @override
  String get tutorTitle => 'Mira, your AI tutor';

  @override
  String get tutorSubtitle => 'Patient, playful, and available at 3 a.m.';

  @override
  String get modeConversation => 'Chat';

  @override
  String get modeGrammar => 'Grammar';

  @override
  String get modeTranslate => 'Translate';

  @override
  String get modeExplain => 'Explain';

  @override
  String get modeRoleplay => 'Role-play';

  @override
  String get aiDisclosureTitle => 'Before you chat with AI';

  @override
  String get aiDisclosureBody =>
      'AI practice is powered by Google Gemini. On the free plan, Google may use these chats to improve its products.';

  @override
  String get aiPrivacyBody =>
      'Please don\'t share personal details — phone number, address, email, passwords, ID numbers or exact location.';

  @override
  String get aiNotHumanBody => 'Mira is an AI, not a human tutor.';

  @override
  String get understood => 'I understand';

  @override
  String usageLimit(int count) {
    return 'Free AI messages left today: $count';
  }

  @override
  String get dailyLimitReached => 'That\'s today\'s free AI limit';

  @override
  String get dailyLimitBody =>
      'Your messages reset at midnight Pacific time. Meanwhile, try flashcards or a lesson — they are unlimited.';

  @override
  String get resetTomorrow => 'Resets at midnight (Pacific)';

  @override
  String get aiOfflineTitle => 'Mira is off duty';

  @override
  String get aiOfflineBody =>
      'The AI server isn\'t reachable. Check your connection or ask the app owner to start the AI backend.';

  @override
  String aiSettingsHint(String url) {
    return 'AI server: $url';
  }

  @override
  String tutorHint(String language) {
    return 'Ask anything about $language…';
  }

  @override
  String get thinking => 'Mira is thinking…';

  @override
  String get clearConversation => 'Clear conversation';

  @override
  String get suggestionsLabel => 'Try saying';

  @override
  String tutorGreetingConversation(String language) {
    return 'Hi! I\'m Mira. Tell me one small thing about your day in $language — I\'ll help if you get stuck.';
  }

  @override
  String tutorGreetingGrammar(String language, String native) {
    return 'Send me a sentence in $language. I\'ll correct it and explain gently in $native.';
  }

  @override
  String tutorGreetingTranslate(String language, String native) {
    return 'Send a word or sentence. I\'ll translate between $language and $native.';
  }

  @override
  String tutorGreetingExplain(String language, String native) {
    return 'Which word or phrase in $language should I explain in $native?';
  }

  @override
  String get tutorGreetingRoleplay =>
      'Pick a scenario: travel, shopping or a job interview. I\'ll play the other person.';

  @override
  String grammarHint(String language) {
    return 'Write a sentence in $language';
  }

  @override
  String get translateHintLabel => 'Word or sentence to translate';

  @override
  String get explainHint => 'A word you want explained';

  @override
  String get roleplayHint => 'Type your line in the scene…';

  @override
  String get roleplayTravel => '✈️ At the airport';

  @override
  String get roleplayShopping => '🛍️ At the market';

  @override
  String get roleplayInterview => '💼 Job interview';

  @override
  String get aiErrorGeneric =>
      'Mira couldn\'t answer just now. Please try again.';

  @override
  String get aiErrorTimeout => 'That took too long. Try a shorter message.';

  @override
  String get learnTitle => 'Your practice nook';

  @override
  String get learnSubtitle => 'Small steps, every day.';

  @override
  String get lessons => 'Lessons';

  @override
  String get phrases => 'phrases';

  @override
  String get flashcards => 'Flashcards';

  @override
  String get quiz => 'Quiz';

  @override
  String get speak => 'Speak';

  @override
  String get streakTitle => 'Streak';

  @override
  String dayStreak(int count) {
    return '$count day streak';
  }

  @override
  String get totalXp => 'Total XP';

  @override
  String get badgesTitle => 'Badges';

  @override
  String get badgesEmpty => 'Complete a lesson to earn your first badge.';

  @override
  String get yourBadges => 'Your badges';

  @override
  String get youLabel => 'You';

  @override
  String get startLesson => 'Start lesson';

  @override
  String get lessonDone => 'Lesson complete!';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get nextCard => 'Next card';

  @override
  String get flipCard => 'Tap to flip';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get correct => 'Correct!';

  @override
  String get notQuite => 'Not quite';

  @override
  String get tryAgain => 'Try again';

  @override
  String get quizDone => 'Quiz complete';

  @override
  String scoreLabel(int correct, int total) {
    return 'You got $correct of $total';
  }

  @override
  String get pronunciationTitle => 'Pronunciation practice';

  @override
  String get pronunciationBody =>
      'Read the phrase out loud, then check yourself. Automated scoring comes later.';

  @override
  String get listenRepeat => 'Say it out loud';

  @override
  String get iSaidIt => 'I said it';

  @override
  String xpEarned(int count) {
    return '+$count XP';
  }

  @override
  String get beginnerLabel => 'Beginner';

  @override
  String get intermediateLabel => 'Intermediate';

  @override
  String get advancedLabel => 'Advanced';

  @override
  String get lockedLabel => 'Locked';

  @override
  String get questionsAnswered => 'Answer all questions to finish.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get interfaceLanguage => 'App language';

  @override
  String get themeLabel => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystem => 'System language';

  @override
  String get safetyCenter => 'Safety center';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm => 'Delete everything?';

  @override
  String get deleteAccountBody =>
      'This removes your profile, matches, messages and XP from this device. This cannot be undone.';

  @override
  String get deleteAccountButton => 'Delete my account';

  @override
  String get accountDeleted => 'Your account was deleted.';

  @override
  String get aboutTitle => 'About';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aiCredits =>
      'AI by Google Gemini. The backend proxy keeps the API key off your phone.';

  @override
  String get nativeLabel => 'Native';

  @override
  String get learningLabel => 'Learning';

  @override
  String get interestsLabel => 'Interests';

  @override
  String get goalLabel => 'Goal';

  @override
  String get timezoneLabel => 'Time zone';

  @override
  String get ageVerified => '18+ verified';

  @override
  String get blockedUsers => 'Blocked people';

  @override
  String get noBlockedUsers => 'Nobody is blocked.';

  @override
  String get resetDemo => 'Reset demo data';

  @override
  String get resetDemoBody => 'Start the demo from scratch.';

  @override
  String get resetDemoButton => 'Reset';

  @override
  String get saved => 'Saved';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get safetyTitle => 'Safety center';

  @override
  String get safetyIntro =>
      'BhashaBridge is for adults 18+. These rules keep practice kind and private.';

  @override
  String get safetyTip1Title => 'Keep contact details private';

  @override
  String get safetyTip1Body =>
      'Chat inside the app. Share your phone, email or address only when you fully trust someone.';

  @override
  String get safetyTip2Title => 'Consent before recording';

  @override
  String get safetyTip2Body =>
      'Calls and voice notes are never recorded without everyone saying yes.';

  @override
  String get safetyTip3Title => 'Block and report';

  @override
  String get safetyTip3Body =>
      'You can block or report anyone from a chat. Reports are private.';

  @override
  String get safetyTip4Title => 'No minors';

  @override
  String get safetyTip4Body =>
      'If you think someone is under 18, report them immediately.';

  @override
  String get safetyTip5Title => 'Meet safely';

  @override
  String get safetyTip5Body =>
      'If you meet in person, choose a public place and tell a friend.';

  @override
  String get aiSafetyTitle => 'AI safety';

  @override
  String get aiSafetyBody =>
      'Mira is an AI. Google may use free-tier AI chats to improve its products, so never share personal details with the AI.';

  @override
  String get reportBlockNote =>
      'In this MVP, reports are stored on your device. They go to the app owner once Firebase is connected.';

  @override
  String get privacyBody =>
      'BhashaBridge keeps your data minimal.\n\nWhat we store: your display name, avatar, languages, level, interests, goal and time zone. In this MVP they stay on your device. When Firebase is connected, they are stored in your Firebase project under your account.\n\nAI chats: messages you send to Mira are forwarded through our backend to Google Gemini. The Gemini API key stays on the server and is never shipped in the app. On Google\'s free tier, prompts and responses may be used by Google to improve its products. Do not share personal details with the AI.\n\nVoice and video: calls happen peer-to-peer. Nobody may record a call without everyone\'s consent.\n\nYour rights: you can delete your account at any time from Profile → Delete account. This removes your local data immediately. Connected services are deleted with the same action.\n\nContact: privacy@bhashabridge.app (replace with your real address before launch).';

  @override
  String get termsBody =>
      'BhashaBridge is a language-exchange app for adults aged 18 and over.\n\nBe kind. Harassment, hate, spam, scams and sexual content are not allowed. Do not ask others for money or personal details.\n\nYou are responsible for what you share. Practice common sense: meet in public, tell a friend, and keep conversations inside the app until you trust someone.\n\nAI practice is provided by Google Gemini and may be unavailable or imperfect. It is not professional advice.\n\nWe may remove accounts that break these rules. You can delete your account at any time.\n\nThis is an MVP. Replace this text with a lawyer-reviewed policy before public launch.';
}
