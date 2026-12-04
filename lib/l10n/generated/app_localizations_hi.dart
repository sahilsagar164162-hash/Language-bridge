// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'भाषाब्रिज';

  @override
  String get appTagline => 'साथ सीखें। अपनी भाषा सिखाएँ।';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get back => 'वापस';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get save => 'सहेजें';

  @override
  String get done => 'हो गया';

  @override
  String get close => 'बंद करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get today => 'आज';

  @override
  String minutes(int count) {
    return '$count मिनट';
  }

  @override
  String xpShort(int count) {
    return '$count XP';
  }

  @override
  String levelShort(String level) {
    return 'स्तर $level';
  }

  @override
  String get search => 'खोजें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get optional => 'वैकल्पिक';

  @override
  String stepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get demoMode => 'डेमो मोड';

  @override
  String get demoModeBody =>
      'आप लोकल डेमो डेटा देख रहे हैं। असली लोगों से मिलान के लिए Firebase जोड़ें।';

  @override
  String get comingSoonBody => 'यह हिस्सा तैयार है और अगले चरण में आएगा।';

  @override
  String get noInternet => 'इंटरनेट कनेक्शन नहीं है।';

  @override
  String get welcomeTitle => 'साथ सीखें। अपनी भाषा सिखाएँ।';

  @override
  String get welcomeSubtitle =>
      'भाषाब्रिज आपको ऐसे मूल वक्ताओं से जोड़ता है जो आपकी भाषा सीखना चाहते हैं — और आप उनकी भाषा सीखते हैं। मुफ़्त, दोस्ताना, 18+ वयस्कों के लिए।';

  @override
  String get ageCheckbox => 'मैं 18 वर्ष या उससे अधिक हूँ';

  @override
  String get termsCheckbox => 'मैं नियम और गोपनीयता नीति से सहमत हूँ';

  @override
  String get ageError =>
      'भाषाब्रिज का उपयोग करने के लिए आपको 18 वर्ष या उससे अधिक होना चाहिए।';

  @override
  String get termsError => 'कृपया नियम और गोपनीयता नीति स्वीकार करें।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get nativeTitle => 'आप मूल रूप से कौन-सी भाषा बोलते हैं?';

  @override
  String get nativeSubtitle => 'वह भाषा चुनें जो आप दूसरों को सिखा सकते हैं।';

  @override
  String get learningTitle => 'आप क्या सीखना चाहते हैं?';

  @override
  String get learningSubtitle => 'आप बाद में और भाषाएँ जोड़ सकते हैं।';

  @override
  String levelTitle(String language) {
    return '$language में आप कितने सहज हैं?';
  }

  @override
  String get levelSubtitle => 'हम इससे सही अभ्यास साथी चुनते हैं।';

  @override
  String get levelA1 => 'शुरुआती';

  @override
  String get levelA2 => 'प्रारंभिक';

  @override
  String get levelB1 => 'मध्यम';

  @override
  String get levelB2 => 'मध्यम-उच्च';

  @override
  String get levelC1 => 'उन्नत';

  @override
  String get levelC2 => 'पारंगत';

  @override
  String get interestsTitle => 'आपकी रुचि किन चीज़ों में है?';

  @override
  String get interestsSubtitle =>
      'कम से कम दो चुनें। साझा रुचियों से बातचीत आसान होती है।';

  @override
  String get interestsHint => '2–5 रुचियाँ चुनें';

  @override
  String get goalTitle => 'आप क्यों सीख रहे हैं?';

  @override
  String get goalSubtitle => 'आपका साथी अभ्यास को उसी हिसाब से ढाल सकता है।';

  @override
  String get timezoneTitle => 'आप दुनिया में कहाँ हैं?';

  @override
  String get timezoneSubtitle =>
      'हम आपके समय क्षेत्र से सक्रिय समय का मिलान करते हैं।';

  @override
  String get timezoneAuto => 'पहचाना गया समय क्षेत्र';

  @override
  String get profileSetupTitle => 'अपना प्रोफ़ाइल बनाएँ';

  @override
  String get profileSetupSubtitle => 'बस एक नाम और एक दोस्ताना चेहरा चाहिए।';

  @override
  String get nameLabel => 'प्रदर्शित नाम';

  @override
  String get nameHint => 'जैसे आन्या';

  @override
  String get bioLabel => 'अपने बारे में एक पंक्ति';

  @override
  String get bioHint => 'मुझे चाय, फ़िल्में और बुरे चुटकुले पसंद हैं।';

  @override
  String get chooseAvatar => 'अवतार चुनें';

  @override
  String get finishSetup => 'मेरा पहला साथी खोजें';

  @override
  String get languageSameError => 'अपनी मूल भाषा से अलग भाषा चुनें।';

  @override
  String get nameError => 'कृपया कम से कम 2 अक्षरों का नाम लिखें।';

  @override
  String get interestTravel => 'यात्रा';

  @override
  String get interestMusic => 'संगीत';

  @override
  String get interestMovies => 'फ़िल्में';

  @override
  String get interestFood => 'खाना';

  @override
  String get interestSports => 'खेल';

  @override
  String get interestBooks => 'किताबें';

  @override
  String get interestGaming => 'गेमिंग';

  @override
  String get interestArt => 'कला';

  @override
  String get interestTech => 'तकनीक';

  @override
  String get interestNature => 'प्रकृति';

  @override
  String get interestFashion => 'फ़ैशन';

  @override
  String get interestFitness => 'फ़िटनेस';

  @override
  String get interestPhotography => 'फ़ोटोग्राफ़ी';

  @override
  String get interestCooking => 'पकाना';

  @override
  String get interestHistory => 'इतिहास';

  @override
  String get interestScience => 'विज्ञान';

  @override
  String get goalFriends => 'दोस्ती';

  @override
  String get goalTravel => 'यात्रा';

  @override
  String get goalWork => 'काम';

  @override
  String get goalCulture => 'संस्कृति';

  @override
  String get goalFamily => 'परिवार';

  @override
  String get navHome => 'होम';

  @override
  String get navMatch => 'मिलान';

  @override
  String get navLearn => 'सीखें';

  @override
  String get navTutor => 'AI ट्यूटर';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String homeGreeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeSubtitle => 'थोड़े भाषा-जादू के लिए तैयार?';

  @override
  String get streakLabel => 'दिन की स्ट्रीक';

  @override
  String get xpLabel => 'XP';

  @override
  String get levelLabel => 'स्तर';

  @override
  String get matchCtaTitle => 'बात करने के लिए कोई खोजें';

  @override
  String get matchCtaSubtitle => 'आपकी भाषा सीख रहे मूल वक्ता ऑनलाइन हैं।';

  @override
  String get findPartner => 'साथी खोजें';

  @override
  String get onlineNow => 'अभी ऑनलाइन';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get demoLabel => 'डेमो साथी';

  @override
  String get todaysTopic => 'आज का विषय';

  @override
  String get aiTutorTitle => 'मीरा के साथ अभ्यास करें';

  @override
  String get aiTutorSubtitle =>
      'बातचीत, व्याकरण और रोल-प्ले के लिए आपकी AI ट्यूटर।';

  @override
  String get practiceNow => 'अभी अभ्यास करें';

  @override
  String get learningPath => 'आपका सीखने का रास्ता';

  @override
  String get continueLearning => 'सीखना जारी रखें';

  @override
  String get matchTitle => 'अपना भाषा-साथी खोजें';

  @override
  String get matchSubtitle => 'भाषा, स्तर, रुचियों और सक्रिय समय से मिलान।';

  @override
  String get searching => 'साथी खोज रहे हैं…';

  @override
  String get searchingSubtitle =>
      'देख रहे हैं कौन ऑनलाइन है और आपकी भाषा बोलता है।';

  @override
  String partnersFound(int count) {
    return '$count साथी मिले';
  }

  @override
  String get noPartnersTitle => 'अभी कोई ऑनलाइन नहीं है';

  @override
  String get noPartnersBody =>
      'जब तक कोई साथी ऑनलाइन आए, आप मीरा (AI ट्यूटर) के साथ अभ्यास कर सकते हैं।';

  @override
  String get practiceWithAi => 'इसके बजाय AI से अभ्यास करें';

  @override
  String get filterOnline => 'केवल ऑनलाइन';

  @override
  String get filterLevel => 'स्तर';

  @override
  String get filterInterests => 'रुचियाँ';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get resetFilters => 'रीसेट';

  @override
  String get allLevels => 'सभी स्तर';

  @override
  String get anyInterest => 'कोई भी रुचि';

  @override
  String matchPercent(int percent) {
    return '$percent% मिलान';
  }

  @override
  String get startChat => 'चैट शुरू करें';

  @override
  String get sayHi => 'नमस्ते कहें';

  @override
  String get online => 'ऑनलाइन';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get matchReasonPair => 'बेहतरीन भाषा जोड़ी';

  @override
  String get matchReasonInterests => 'साझा रुचियाँ';

  @override
  String get matchReasonLevel => 'समान स्तर';

  @override
  String get matchReasonTimezone => 'लगभग एक जैसे समय पर सक्रिय';

  @override
  String chatInputHint(String language) {
    return '$language में लिखें…';
  }

  @override
  String get voiceNoteTitle => 'वॉइस नोट';

  @override
  String get recordingHint => 'रिकॉर्ड हो रहा है… रोकने के लिए टैप करें';

  @override
  String get tapToStop => 'रोकने के लिए टैप करें';

  @override
  String get send => 'भेजें';

  @override
  String get translate => 'अनुवाद करें';

  @override
  String get translating => 'अनुवाद हो रहा है…';

  @override
  String get translationLabel => 'अनुवाद';

  @override
  String get correctSentence => 'मेरा वाक्य सुधारें';

  @override
  String get correctionLabel => 'सुधार';

  @override
  String get askTutor => 'AI ट्यूटर से पूछें';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String get report => 'रिपोर्ट करें';

  @override
  String get block => 'ब्लॉक करें';

  @override
  String get clearChat => 'चैट साफ़ करें';

  @override
  String get clearChatConfirm => 'इस चैट के सभी संदेश हटाएँ?';

  @override
  String get timerTitle => 'बोलने का समय';

  @override
  String get timerSubtitle => 'समय बराबर बाँटने की कोशिश करें।';

  @override
  String myTurnLabel(String language) {
    return 'आपकी $language';
  }

  @override
  String theirTurnLabel(String language) {
    return 'उनकी $language';
  }

  @override
  String get startTimer => 'टाइमर शुरू करें';

  @override
  String get pauseTimer => 'रोकें';

  @override
  String get splitEven => 'संतुलित';

  @override
  String get topicCardsTitle => 'विषय कार्ड';

  @override
  String get drawCard => 'दूसरा कार्ड निकालें';

  @override
  String get rolePlayTitle => 'रोल-प्ले';

  @override
  String get rolePlaySubtitle => 'साथ में जीवन का कोई दृश्य निभाएँ।';

  @override
  String get wordGameTitle => 'शब्द खेल';

  @override
  String get wordGameSubtitle => 'बिना शब्द बोले उसे समझाएँ।';

  @override
  String get cultureTitle => 'संस्कृति चुनौती';

  @override
  String get cultureSubtitle => 'अपने देश की एक परंपरा बताएँ।';

  @override
  String get thinkOfWord => 'एक शब्द सोचें';

  @override
  String guessPrompt(String language) {
    return '$language में समझाएँ — शब्द न बोलें!';
  }

  @override
  String get newWord => 'नया शब्द';

  @override
  String get reportTitle => 'इस व्यक्ति को रिपोर्ट करें';

  @override
  String get reportSubtitle => 'रिपोर्ट गोपनीय हैं। हमारी टीम उन्हें देखती है।';

  @override
  String get reportHarassment => 'उत्पीड़न या नफ़रत';

  @override
  String get reportSpam => 'स्पैम या धोखाधड़ी';

  @override
  String get reportMinor => '18 से कम / सुरक्षा जोखिम';

  @override
  String get reportOther => 'कुछ और';

  @override
  String get reportSent => 'धन्यवाद — हमें आपकी रिपोर्ट मिल गई।';

  @override
  String blockTitle(String name) {
    return '$name को ब्लॉक करें?';
  }

  @override
  String get blockBody =>
      'वे आपको संदेश नहीं भेज पाएँगे और न ही आपकी प्रोफ़ाइल देख पाएँगे।';

  @override
  String get userBlocked => 'ब्लॉक किया गया';

  @override
  String chatEmptyHint(String language) {
    return '$language में नमस्ते कहें 👋';
  }

  @override
  String get typing => 'लिख रहे हैं…';

  @override
  String get demoPartnerNote => 'डेमो साथी: Firebase जोड़ने तक जवाब नकली हैं।';

  @override
  String get voiceDemoNote =>
      'वॉइस नोट अभी UI डेमो है — रिकॉर्डिंग अगले बिल्ड में आएगी।';

  @override
  String get callAudio => 'ऑडियो कॉल';

  @override
  String get callVideo => 'वीडियो कॉल';

  @override
  String get callsComingSoon =>
      'कॉल के लिए दोनों की सहमति ज़रूरी है। यह MVP के बाद आएगा।';

  @override
  String get recordingConsent =>
      'सभी की सहमति के बिना कोई कॉल रिकॉर्ड नहीं कर सकता।';

  @override
  String get safetyNotice =>
      'निजी जानकारी निजी रखें। असहज बात हो तो रिपोर्ट करें।';

  @override
  String get tutorTitle => 'मीरा, आपकी AI ट्यूटर';

  @override
  String get tutorSubtitle => 'धैर्यवान, मज़ेदार, और रात 3 बजे भी उपलब्ध।';

  @override
  String get modeConversation => 'बातचीत';

  @override
  String get modeGrammar => 'व्याकरण';

  @override
  String get modeTranslate => 'अनुवाद';

  @override
  String get modeExplain => 'समझाएँ';

  @override
  String get modeRoleplay => 'रोल-प्ले';

  @override
  String get aiDisclosureTitle => 'AI से चैट करने से पहले';

  @override
  String get aiDisclosureBody =>
      'AI अभ्यास Google Gemini से चलता है। मुफ़्त प्लान पर Google इन चैट का उपयोग अपने उत्पाद सुधारने के लिए कर सकता है।';

  @override
  String get aiPrivacyBody =>
      'कृपया निजी जानकारी साझा न करें — फ़ोन नंबर, पता, ईमेल, पासवर्ड, आईडी नंबर या सटीक स्थान।';

  @override
  String get aiNotHumanBody => 'मीरा एक AI है, इंसानी ट्यूटर नहीं।';

  @override
  String get understood => 'मैं समझ गया/गई';

  @override
  String usageLimit(int count) {
    return 'आज बचे मुफ़्त AI संदेश: $count';
  }

  @override
  String get dailyLimitReached => 'आज की मुफ़्त AI सीमा पूरी हो गई';

  @override
  String get dailyLimitBody =>
      'आपके संदेश पैसिफ़िक समय के मध्यरात्रि में रीसेट होंगे। तब तक फ़्लैशकार्ड या पाठ आज़माएँ — वे असीमित हैं।';

  @override
  String get resetTomorrow => 'मध्यरात्रि (पैसिफ़िक) पर रीसेट';

  @override
  String get aiOfflineTitle => 'मीरा अभी उपलब्ध नहीं';

  @override
  String get aiOfflineBody =>
      'AI सर्वर से संपर्क नहीं हो रहा। अपना कनेक्शन जाँचें या ऐप मालिक से AI बैकएंड शुरू करने को कहें।';

  @override
  String aiSettingsHint(String url) {
    return 'AI सर्वर: $url';
  }

  @override
  String tutorHint(String language) {
    return '$language के बारे में कुछ भी पूछें…';
  }

  @override
  String get thinking => 'मीरा सोच रही है…';

  @override
  String get clearConversation => 'बातचीत साफ़ करें';

  @override
  String get suggestionsLabel => 'यह कहकर देखें';

  @override
  String tutorGreetingConversation(String language) {
    return 'नमस्ते! मैं मीरा हूँ। $language में अपने दिन की कोई एक छोटी बात बताइए — अटकें तो मैं मदद करूँगी।';
  }

  @override
  String tutorGreetingGrammar(String language, String native) {
    return '$language में एक वाक्य भेजें। मैं उसे सुधारकर $native में प्यार से समझाऊँगी।';
  }

  @override
  String tutorGreetingTranslate(String language, String native) {
    return 'कोई शब्द या वाक्य भेजें। मैं $language और $native के बीच अनुवाद करूँगी।';
  }

  @override
  String tutorGreetingExplain(String language, String native) {
    return '$language का कौन-सा शब्द या वाक्य $native में समझाऊँ?';
  }

  @override
  String get tutorGreetingRoleplay =>
      'कोई परिदृश्य चुनें: यात्रा, खरीदारी या नौकरी का इंटरव्यू। मैं दूसरा व्यक्ति बनूँगी।';

  @override
  String grammarHint(String language) {
    return '$language में एक वाक्य लिखें';
  }

  @override
  String get translateHintLabel => 'अनुवाद के लिए शब्द या वाक्य';

  @override
  String get explainHint => 'जो शब्द समझना है';

  @override
  String get roleplayHint => 'दृश्य में अपनी पंक्ति लिखें…';

  @override
  String get roleplayTravel => '✈️ हवाई अड्डे पर';

  @override
  String get roleplayShopping => '🛍️ बाज़ार में';

  @override
  String get roleplayInterview => '💼 नौकरी का इंटरव्यू';

  @override
  String get aiErrorGeneric =>
      'मीरा अभी जवाब नहीं दे सकी। कृपया फिर कोशिश करें।';

  @override
  String get aiErrorTimeout => 'बहुत समय लगा। छोटा संदेश आज़माएँ।';

  @override
  String get learnTitle => 'आपका अभ्यास कोना';

  @override
  String get learnSubtitle => 'हर दिन छोटे कदम।';

  @override
  String get lessons => 'पाठ';

  @override
  String get phrases => 'वाक्यांश';

  @override
  String get flashcards => 'फ़्लैशकार्ड';

  @override
  String get quiz => 'क्विज़';

  @override
  String get speak => 'बोलें';

  @override
  String get streakTitle => 'स्ट्रीक';

  @override
  String dayStreak(int count) {
    return '$count दिन की स्ट्रीक';
  }

  @override
  String get totalXp => 'कुल XP';

  @override
  String get badgesTitle => 'बैज';

  @override
  String get badgesEmpty => 'पहला बैज कमाने के लिए एक पाठ पूरा करें।';

  @override
  String get yourBadges => 'आपके बैज';

  @override
  String get youLabel => 'आप';

  @override
  String get startLesson => 'पाठ शुरू करें';

  @override
  String get lessonDone => 'पाठ पूरा हुआ!';

  @override
  String get markComplete => 'पूरा हुआ चिह्नित करें';

  @override
  String get nextCard => 'अगला कार्ड';

  @override
  String get flipCard => 'पलटने के लिए टैप करें';

  @override
  String get showAnswer => 'उत्तर दिखाएँ';

  @override
  String get correct => 'सही!';

  @override
  String get notQuite => 'थोड़ा अलग';

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get quizDone => 'क्विज़ पूरा';

  @override
  String scoreLabel(int correct, int total) {
    return 'आपने $total में से $correct सही किए';
  }

  @override
  String get pronunciationTitle => 'उच्चारण अभ्यास';

  @override
  String get pronunciationBody =>
      'वाक्यांश को ज़ोर से पढ़ें, फिर खुद जाँचें। स्वचालित स्कोरिंग बाद में आएगी।';

  @override
  String get listenRepeat => 'ज़ोर से बोलें';

  @override
  String get iSaidIt => 'मैंने बोल दिया';

  @override
  String xpEarned(int count) {
    return '+$count XP';
  }

  @override
  String get beginnerLabel => 'शुरुआती';

  @override
  String get intermediateLabel => 'मध्यम';

  @override
  String get advancedLabel => 'उन्नत';

  @override
  String get lockedLabel => 'लॉक';

  @override
  String get questionsAnswered => 'पूरा करने के लिए सभी प्रश्नों के उत्तर दें।';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get editProfile => 'प्रोफ़ाइल संपादित करें';

  @override
  String get interfaceLanguage => 'ऐप भाषा';

  @override
  String get themeLabel => 'रूप';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get languageSystem => 'सिस्टम भाषा';

  @override
  String get safetyCenter => 'सुरक्षा केंद्र';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get termsOfUse => 'उपयोग की शर्तें';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountConfirm => 'सब कुछ हटाएँ?';

  @override
  String get deleteAccountBody =>
      'यह इस डिवाइस से आपकी प्रोफ़ाइल, मिलान, संदेश और XP हटा देगा। इसे वापस नहीं लाया जा सकता।';

  @override
  String get deleteAccountButton => 'मेरा खाता हटाएँ';

  @override
  String get accountDeleted => 'आपका खाता हटा दिया गया।';

  @override
  String get aboutTitle => 'जानकारी';

  @override
  String versionLabel(String version) {
    return 'संस्करण $version';
  }

  @override
  String get aiCredits =>
      'AI: Google Gemini. बैकएंड प्रॉक्सी API कुंजी को आपके फ़ोन से दूर रखती है।';

  @override
  String get nativeLabel => 'मूल भाषा';

  @override
  String get learningLabel => 'सीख रहे हैं';

  @override
  String get interestsLabel => 'रुचियाँ';

  @override
  String get goalLabel => 'लक्ष्य';

  @override
  String get timezoneLabel => 'समय क्षेत्र';

  @override
  String get ageVerified => '18+ सत्यापित';

  @override
  String get blockedUsers => 'ब्लॉक किए लोग';

  @override
  String get noBlockedUsers => 'कोई ब्लॉक नहीं है।';

  @override
  String get resetDemo => 'डेमो डेटा रीसेट करें';

  @override
  String get resetDemoBody => 'डेमो फिर से शुरू करें।';

  @override
  String get resetDemoButton => 'रीसेट';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get profileSaved => 'प्रोफ़ाइल अपडेट हुई';

  @override
  String get safetyTitle => 'सुरक्षा केंद्र';

  @override
  String get safetyIntro =>
      'भाषाब्रिज 18+ वयस्कों के लिए है। ये नियम अभ्यास को सुरक्षित और निजी रखते हैं।';

  @override
  String get safetyTip1Title => 'संपर्क जानकारी निजी रखें';

  @override
  String get safetyTip1Body =>
      'ऐप के अंदर ही चैट करें। फ़ोन, ईमेल या पता तभी साझा करें जब आप किसी पर पूरा भरोसा करें।';

  @override
  String get safetyTip2Title => 'रिकॉर्डिंग से पहले सहमति';

  @override
  String get safetyTip2Body =>
      'सभी की सहमति के बिना कॉल या वॉइस नोट कभी रिकॉर्ड नहीं होते।';

  @override
  String get safetyTip3Title => 'ब्लॉक और रिपोर्ट';

  @override
  String get safetyTip3Body =>
      'आप किसी को भी चैट से ब्लॉक या रिपोर्ट कर सकते हैं। रिपोर्ट गोपनीय हैं।';

  @override
  String get safetyTip4Title => 'कोई नाबालिग नहीं';

  @override
  String get safetyTip4Body =>
      'अगर आपको लगे कि कोई 18 से कम है, तो तुरंत रिपोर्ट करें।';

  @override
  String get safetyTip5Title => 'सुरक्षित मुलाकात';

  @override
  String get safetyTip5Body =>
      'अगर आमने-सामने मिलें, तो सार्वजनिक जगह चुनें और किसी दोस्त को बताएँ।';

  @override
  String get aiSafetyTitle => 'AI सुरक्षा';

  @override
  String get aiSafetyBody =>
      'मीरा एक AI है। Google मुफ़्त-स्तर की AI चैट का उपयोग अपने उत्पाद सुधारने के लिए कर सकता है, इसलिए AI से कभी निजी जानकारी साझा न करें।';

  @override
  String get reportBlockNote =>
      'इस MVP में रिपोर्ट आपके डिवाइस पर सहेजी जाती हैं। Firebase जुड़ने पर वे ऐप मालिक तक पहुँचेंगी।';

  @override
  String get privacyBody =>
      'भाषाब्रिज आपका कम से कम डेटा रखता है।\n\nहम क्या रखते हैं: आपका प्रदर्शित नाम, अवतार, भाषाएँ, स्तर, रुचियाँ, लक्ष्य और समय क्षेत्र। इस MVP में ये आपके डिवाइस पर रहते हैं। Firebase जुड़ने पर वे आपके Firebase प्रोजेक्ट में आपके खाते के अंतर्गत रहेंगे।\n\nAI चैट: मीरा को भेजे गए संदेश हमारे बैकएंड से Google Gemini तक जाते हैं। Gemini API कुंजी सर्वर पर रहती है और ऐप में कभी नहीं भेजी जाती। Google के मुफ़्त स्तर पर प्रॉम्प्ट और जवाब Google अपने उत्पाद सुधारने के लिए उपयोग कर सकता है। AI से निजी जानकारी साझा न करें।\n\nआवाज़ और वीडियो: कॉल पीयर-टू-पीयर होते हैं। सभी की सहमति के बिना कोई कॉल रिकॉर्ड नहीं कर सकता।\n\nआपके अधिकार: आप प्रोफ़ाइल → खाता हटाएँ से कभी भी अपना खाता हटा सकते हैं। इससे आपका लोकल डेटा तुरंत हट जाता है। जुड़ी सेवाओं का डेटा भी इसी क्रिया से हटता है।\n\nसंपर्क: privacy@bhashabridge.app (लॉन्च से पहले अपना असली पता डालें)।';

  @override
  String get termsBody =>
      'भाषाब्रिज 18 वर्ष और उससे अधिक उम्र के वयस्कों के लिए भाषा-अभ्यास ऐप है।\n\nदयालु रहें। उत्पीड़न, नफ़रत, स्पैम, धोखाधड़ी और यौन सामग्री मना है। दूसरों से पैसे या निजी जानकारी न माँगें।\n\nआप जो साझा करते हैं उसके आप खुद ज़िम्मेदार हैं। सामान्य समझ रखें: सार्वजनिक जगह मिलें, किसी दोस्त को बताएँ, और जब तक भरोसा न बने तब तक बातचीत ऐप में ही रखें।\n\nAI अभ्यास Google Gemini से मिलता है और कभी-कभी उपलब्ध न हो या गलत हो सकता है। यह पेशेवर सलाह नहीं है।\n\nइन नियमों को तोड़ने वाले खातों को हम हटा सकते हैं। आप कभी भी अपना खाता हटा सकते हैं।\n\nयह एक MVP है। सार्वजनिक लॉन्च से पहले इस पाठ को वकील से जाँची गई नीति से बदलें।';
}
