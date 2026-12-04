import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BhashaBridge'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Learn together. Teach back.'**
  String get appTagline;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @xpShort.
  ///
  /// In en, this message translates to:
  /// **'{count} XP'**
  String xpShort(int count);

  /// No description provided for @levelShort.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelShort(String level);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoMode;

  /// No description provided for @demoModeBody.
  ///
  /// In en, this message translates to:
  /// **'You are exploring local demo data. Connect Firebase to match with real people.'**
  String get demoModeBody;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part is designed and arrives in the next milestone.'**
  String get comingSoonBody;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get noInternet;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn together. Teach back.'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BhashaBridge pairs you with native speakers who want to learn your language — and you learn theirs. Free, friendly, for adults 18+.'**
  String get welcomeSubtitle;

  /// No description provided for @ageCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get ageCheckbox;

  /// No description provided for @termsCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms and Privacy Policy'**
  String get termsCheckbox;

  /// No description provided for @ageError.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use BhashaBridge.'**
  String get ageError;

  /// No description provided for @termsError.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms and Privacy Policy.'**
  String get termsError;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @nativeTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you speak natively?'**
  String get nativeTitle;

  /// No description provided for @nativeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the language you can help others learn.'**
  String get nativeSubtitle;

  /// No description provided for @learningTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn?'**
  String get learningTitle;

  /// No description provided for @learningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can add more languages later.'**
  String get learningSubtitle;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'How comfortable are you in {language}?'**
  String levelTitle(String language);

  /// No description provided for @levelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We use this to find the right practice partners.'**
  String get levelSubtitle;

  /// No description provided for @levelA1.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelA1;

  /// No description provided for @levelA2.
  ///
  /// In en, this message translates to:
  /// **'Elementary'**
  String get levelA2;

  /// No description provided for @levelB1.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelB1;

  /// No description provided for @levelB2.
  ///
  /// In en, this message translates to:
  /// **'Upper intermediate'**
  String get levelB2;

  /// No description provided for @levelC1.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelC1;

  /// No description provided for @levelC2.
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get levelC2;

  /// No description provided for @interestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you into?'**
  String get interestsTitle;

  /// No description provided for @interestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two. Shared interests make conversations flow.'**
  String get interestsSubtitle;

  /// No description provided for @interestsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick 2–5 interests'**
  String get interestsHint;

  /// No description provided for @goalTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you learning?'**
  String get goalTitle;

  /// No description provided for @goalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your partner can tailor the practice.'**
  String get goalSubtitle;

  /// No description provided for @timezoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Where in the world are you?'**
  String get timezoneTitle;

  /// No description provided for @timezoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We use your time zone to match active hours.'**
  String get timezoneSubtitle;

  /// No description provided for @timezoneAuto.
  ///
  /// In en, this message translates to:
  /// **'Detected time zone'**
  String get timezoneAuto;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A name and a friendly face are all you need.'**
  String get profileSetupSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Aanya'**
  String get nameHint;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'A line about you'**
  String get bioLabel;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'I love chai, films and bad jokes.'**
  String get bioHint;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get chooseAvatar;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Find my first partner'**
  String get finishSetup;

  /// No description provided for @languageSameError.
  ///
  /// In en, this message translates to:
  /// **'Pick a language different from your native language.'**
  String get languageSameError;

  /// No description provided for @nameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name with at least 2 letters.'**
  String get nameError;

  /// No description provided for @interestTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get interestTravel;

  /// No description provided for @interestMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get interestMusic;

  /// No description provided for @interestMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get interestMovies;

  /// No description provided for @interestFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get interestFood;

  /// No description provided for @interestSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get interestSports;

  /// No description provided for @interestBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get interestBooks;

  /// No description provided for @interestGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get interestGaming;

  /// No description provided for @interestArt.
  ///
  /// In en, this message translates to:
  /// **'Art'**
  String get interestArt;

  /// No description provided for @interestTech.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get interestTech;

  /// No description provided for @interestNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get interestNature;

  /// No description provided for @interestFashion.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get interestFashion;

  /// No description provided for @interestFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get interestFitness;

  /// No description provided for @interestPhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get interestPhotography;

  /// No description provided for @interestCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get interestCooking;

  /// No description provided for @interestHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get interestHistory;

  /// No description provided for @interestScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get interestScience;

  /// No description provided for @goalFriends.
  ///
  /// In en, this message translates to:
  /// **'Make friends'**
  String get goalFriends;

  /// No description provided for @goalTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get goalTravel;

  /// No description provided for @goalWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get goalWork;

  /// No description provided for @goalCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get goalCulture;

  /// No description provided for @goalFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get goalFamily;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get navMatch;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navTutor.
  ///
  /// In en, this message translates to:
  /// **'AI Tutor'**
  String get navTutor;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for a little language magic?'**
  String get homeSubtitle;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get streakLabel;

  /// No description provided for @xpLabel.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get xpLabel;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// No description provided for @matchCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Find someone to talk to'**
  String get matchCtaTitle;

  /// No description provided for @matchCtaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Native speakers learning your language are online.'**
  String get matchCtaSubtitle;

  /// No description provided for @findPartner.
  ///
  /// In en, this message translates to:
  /// **'Find a partner'**
  String get findPartner;

  /// No description provided for @onlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get onlineNow;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @demoLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo partners'**
  String get demoLabel;

  /// No description provided for @todaysTopic.
  ///
  /// In en, this message translates to:
  /// **'Today\'s topic'**
  String get todaysTopic;

  /// No description provided for @aiTutorTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice with Mira'**
  String get aiTutorTitle;

  /// No description provided for @aiTutorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI tutor for conversation, grammar and role-play.'**
  String get aiTutorSubtitle;

  /// No description provided for @practiceNow.
  ///
  /// In en, this message translates to:
  /// **'Practice now'**
  String get practiceNow;

  /// No description provided for @learningPath.
  ///
  /// In en, this message translates to:
  /// **'Your learning path'**
  String get learningPath;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get continueLearning;

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your language buddy'**
  String get matchTitle;

  /// No description provided for @matchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Matched by languages, level, interests and active hours.'**
  String get matchSubtitle;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Listening for partners…'**
  String get searching;

  /// No description provided for @searchingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checking who is online and speaks your language.'**
  String get searchingSubtitle;

  /// No description provided for @partnersFound.
  ///
  /// In en, this message translates to:
  /// **'{count} partners found'**
  String partnersFound(int count);

  /// No description provided for @noPartnersTitle.
  ///
  /// In en, this message translates to:
  /// **'No one is online right now'**
  String get noPartnersTitle;

  /// No description provided for @noPartnersBody.
  ///
  /// In en, this message translates to:
  /// **'Practice with Mira, your AI tutor, until a partner comes online.'**
  String get noPartnersBody;

  /// No description provided for @practiceWithAi.
  ///
  /// In en, this message translates to:
  /// **'Practice with AI instead'**
  String get practiceWithAi;

  /// No description provided for @filterOnline.
  ///
  /// In en, this message translates to:
  /// **'Online only'**
  String get filterOnline;

  /// No description provided for @filterLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get filterLevel;

  /// No description provided for @filterInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get filterInterests;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @allLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get allLevels;

  /// No description provided for @anyInterest.
  ///
  /// In en, this message translates to:
  /// **'Any interest'**
  String get anyInterest;

  /// No description provided for @matchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String matchPercent(int percent);

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get startChat;

  /// No description provided for @sayHi.
  ///
  /// In en, this message translates to:
  /// **'Say hi'**
  String get sayHi;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @matchReasonPair.
  ///
  /// In en, this message translates to:
  /// **'Perfect language pair'**
  String get matchReasonPair;

  /// No description provided for @matchReasonInterests.
  ///
  /// In en, this message translates to:
  /// **'Shared interests'**
  String get matchReasonInterests;

  /// No description provided for @matchReasonLevel.
  ///
  /// In en, this message translates to:
  /// **'Similar level'**
  String get matchReasonLevel;

  /// No description provided for @matchReasonTimezone.
  ///
  /// In en, this message translates to:
  /// **'Active at similar hours'**
  String get matchReasonTimezone;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Write in {language}…'**
  String chatInputHint(String language);

  /// No description provided for @voiceNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNoteTitle;

  /// No description provided for @recordingHint.
  ///
  /// In en, this message translates to:
  /// **'Recording… tap to stop'**
  String get recordingHint;

  /// No description provided for @tapToStop.
  ///
  /// In en, this message translates to:
  /// **'Tap to stop'**
  String get tapToStop;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translating;

  /// No description provided for @translationLabel.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translationLabel;

  /// No description provided for @correctSentence.
  ///
  /// In en, this message translates to:
  /// **'Correct my sentence'**
  String get correctSentence;

  /// No description provided for @correctionLabel.
  ///
  /// In en, this message translates to:
  /// **'Correction'**
  String get correctionLabel;

  /// No description provided for @askTutor.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI tutor'**
  String get askTutor;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get clearChat;

  /// No description provided for @clearChatConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all messages in this chat?'**
  String get clearChatConfirm;

  /// No description provided for @timerTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaking time'**
  String get timerTitle;

  /// No description provided for @timerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try to split the time evenly.'**
  String get timerSubtitle;

  /// No description provided for @myTurnLabel.
  ///
  /// In en, this message translates to:
  /// **'Your {language}'**
  String myTurnLabel(String language);

  /// No description provided for @theirTurnLabel.
  ///
  /// In en, this message translates to:
  /// **'Their {language}'**
  String theirTurnLabel(String language);

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get startTimer;

  /// No description provided for @pauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseTimer;

  /// No description provided for @splitEven.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get splitEven;

  /// No description provided for @topicCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic cards'**
  String get topicCardsTitle;

  /// No description provided for @drawCard.
  ///
  /// In en, this message translates to:
  /// **'Draw another'**
  String get drawCard;

  /// No description provided for @rolePlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Role-play'**
  String get rolePlayTitle;

  /// No description provided for @rolePlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Act out a real-life scene together.'**
  String get rolePlaySubtitle;

  /// No description provided for @wordGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Word game'**
  String get wordGameTitle;

  /// No description provided for @wordGameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Describe a word without saying it.'**
  String get wordGameSubtitle;

  /// No description provided for @cultureTitle.
  ///
  /// In en, this message translates to:
  /// **'Culture challenge'**
  String get cultureTitle;

  /// No description provided for @cultureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Swap one tradition from your country.'**
  String get cultureSubtitle;

  /// No description provided for @thinkOfWord.
  ///
  /// In en, this message translates to:
  /// **'Think of a word'**
  String get thinkOfWord;

  /// No description provided for @guessPrompt.
  ///
  /// In en, this message translates to:
  /// **'Describe it in {language} — don\'t say the word!'**
  String guessPrompt(String language);

  /// No description provided for @newWord.
  ///
  /// In en, this message translates to:
  /// **'New word'**
  String get newWord;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this person'**
  String get reportTitle;

  /// No description provided for @reportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reports are private. Our team reviews them.'**
  String get reportSubtitle;

  /// No description provided for @reportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get reportHarassment;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get reportSpam;

  /// No description provided for @reportMinor.
  ///
  /// In en, this message translates to:
  /// **'Under 18 / safety risk'**
  String get reportMinor;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks — we received your report.'**
  String get reportSent;

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to message you or see your profile.'**
  String get blockBody;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get userBlocked;

  /// No description provided for @chatEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Say hello in {language} 👋'**
  String chatEmptyHint(String language);

  /// No description provided for @typing.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get typing;

  /// No description provided for @demoPartnerNote.
  ///
  /// In en, this message translates to:
  /// **'Demo partner: replies are simulated until you connect Firebase.'**
  String get demoPartnerNote;

  /// No description provided for @voiceDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Voice notes are a UI demo for now — recording arrives in the next build.'**
  String get voiceDemoNote;

  /// No description provided for @callAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio call'**
  String get callAudio;

  /// No description provided for @callVideo.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get callVideo;

  /// No description provided for @callsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Calls need both people to accept. This arrives after the MVP.'**
  String get callsComingSoon;

  /// No description provided for @recordingConsent.
  ///
  /// In en, this message translates to:
  /// **'Nobody can record a call without everyone\'s consent.'**
  String get recordingConsent;

  /// No description provided for @safetyNotice.
  ///
  /// In en, this message translates to:
  /// **'Keep private details private. Report anything uncomfortable.'**
  String get safetyNotice;

  /// No description provided for @tutorTitle.
  ///
  /// In en, this message translates to:
  /// **'Mira, your AI tutor'**
  String get tutorTitle;

  /// No description provided for @tutorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Patient, playful, and available at 3 a.m.'**
  String get tutorSubtitle;

  /// No description provided for @modeConversation.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get modeConversation;

  /// No description provided for @modeGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get modeGrammar;

  /// No description provided for @modeTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get modeTranslate;

  /// No description provided for @modeExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain'**
  String get modeExplain;

  /// No description provided for @modeRoleplay.
  ///
  /// In en, this message translates to:
  /// **'Role-play'**
  String get modeRoleplay;

  /// No description provided for @aiDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you chat with AI'**
  String get aiDisclosureTitle;

  /// No description provided for @aiDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'AI practice is powered by Google Gemini. On the free plan, Google may use these chats to improve its products.'**
  String get aiDisclosureBody;

  /// No description provided for @aiPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t share personal details — phone number, address, email, passwords, ID numbers or exact location.'**
  String get aiPrivacyBody;

  /// No description provided for @aiNotHumanBody.
  ///
  /// In en, this message translates to:
  /// **'Mira is an AI, not a human tutor.'**
  String get aiNotHumanBody;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get understood;

  /// No description provided for @usageLimit.
  ///
  /// In en, this message translates to:
  /// **'Free AI messages left today: {count}'**
  String usageLimit(int count);

  /// No description provided for @dailyLimitReached.
  ///
  /// In en, this message translates to:
  /// **'That\'s today\'s free AI limit'**
  String get dailyLimitReached;

  /// No description provided for @dailyLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Your messages reset at midnight Pacific time. Meanwhile, try flashcards or a lesson — they are unlimited.'**
  String get dailyLimitBody;

  /// No description provided for @resetTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Resets at midnight (Pacific)'**
  String get resetTomorrow;

  /// No description provided for @aiOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Mira is off duty'**
  String get aiOfflineTitle;

  /// No description provided for @aiOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'The AI server isn\'t reachable. Check your connection or ask the app owner to start the AI backend.'**
  String get aiOfflineBody;

  /// No description provided for @aiSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'AI server: {url}'**
  String aiSettingsHint(String url);

  /// No description provided for @tutorHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about {language}…'**
  String tutorHint(String language);

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Mira is thinking…'**
  String get thinking;

  /// No description provided for @clearConversation.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get clearConversation;

  /// No description provided for @suggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Try saying'**
  String get suggestionsLabel;

  /// No description provided for @tutorGreetingConversation.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m Mira. Tell me one small thing about your day in {language} — I\'ll help if you get stuck.'**
  String tutorGreetingConversation(String language);

  /// No description provided for @tutorGreetingGrammar.
  ///
  /// In en, this message translates to:
  /// **'Send me a sentence in {language}. I\'ll correct it and explain gently in {native}.'**
  String tutorGreetingGrammar(String language, String native);

  /// No description provided for @tutorGreetingTranslate.
  ///
  /// In en, this message translates to:
  /// **'Send a word or sentence. I\'ll translate between {language} and {native}.'**
  String tutorGreetingTranslate(String language, String native);

  /// No description provided for @tutorGreetingExplain.
  ///
  /// In en, this message translates to:
  /// **'Which word or phrase in {language} should I explain in {native}?'**
  String tutorGreetingExplain(String language, String native);

  /// No description provided for @tutorGreetingRoleplay.
  ///
  /// In en, this message translates to:
  /// **'Pick a scenario: travel, shopping or a job interview. I\'ll play the other person.'**
  String get tutorGreetingRoleplay;

  /// No description provided for @grammarHint.
  ///
  /// In en, this message translates to:
  /// **'Write a sentence in {language}'**
  String grammarHint(String language);

  /// No description provided for @translateHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Word or sentence to translate'**
  String get translateHintLabel;

  /// No description provided for @explainHint.
  ///
  /// In en, this message translates to:
  /// **'A word you want explained'**
  String get explainHint;

  /// No description provided for @roleplayHint.
  ///
  /// In en, this message translates to:
  /// **'Type your line in the scene…'**
  String get roleplayHint;

  /// No description provided for @roleplayTravel.
  ///
  /// In en, this message translates to:
  /// **'✈️ At the airport'**
  String get roleplayTravel;

  /// No description provided for @roleplayShopping.
  ///
  /// In en, this message translates to:
  /// **'🛍️ At the market'**
  String get roleplayShopping;

  /// No description provided for @roleplayInterview.
  ///
  /// In en, this message translates to:
  /// **'💼 Job interview'**
  String get roleplayInterview;

  /// No description provided for @aiErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Mira couldn\'t answer just now. Please try again.'**
  String get aiErrorGeneric;

  /// No description provided for @aiErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'That took too long. Try a shorter message.'**
  String get aiErrorTimeout;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Your practice nook'**
  String get learnTitle;

  /// No description provided for @learnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Small steps, every day.'**
  String get learnSubtitle;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @phrases.
  ///
  /// In en, this message translates to:
  /// **'phrases'**
  String get phrases;

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @quiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quiz;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speak;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakTitle;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String dayStreak(int count);

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get totalXp;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// No description provided for @badgesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete a lesson to earn your first badge.'**
  String get badgesEmpty;

  /// No description provided for @yourBadges.
  ///
  /// In en, this message translates to:
  /// **'Your badges'**
  String get yourBadges;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @startLesson.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get startLesson;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonDone;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @nextCard.
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get nextCard;

  /// No description provided for @flipCard.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip'**
  String get flipCard;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get showAnswer;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get correct;

  /// No description provided for @notQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get notQuite;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @quizDone.
  ///
  /// In en, this message translates to:
  /// **'Quiz complete'**
  String get quizDone;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'You got {correct} of {total}'**
  String scoreLabel(int correct, int total);

  /// No description provided for @pronunciationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation practice'**
  String get pronunciationTitle;

  /// No description provided for @pronunciationBody.
  ///
  /// In en, this message translates to:
  /// **'Read the phrase out loud, then check yourself. Automated scoring comes later.'**
  String get pronunciationBody;

  /// No description provided for @listenRepeat.
  ///
  /// In en, this message translates to:
  /// **'Say it out loud'**
  String get listenRepeat;

  /// No description provided for @iSaidIt.
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get iSaidIt;

  /// No description provided for @xpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{count} XP'**
  String xpEarned(int count);

  /// No description provided for @beginnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get beginnerLabel;

  /// No description provided for @intermediateLabel.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get intermediateLabel;

  /// No description provided for @advancedLabel.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advancedLabel;

  /// No description provided for @lockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockedLabel;

  /// No description provided for @questionsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answer all questions to finish.'**
  String get questionsAnswered;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get interfaceLanguage;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @safetyCenter.
  ///
  /// In en, this message translates to:
  /// **'Safety center'**
  String get safetyCenter;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your profile, matches, messages and XP from this device. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountButton;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleted;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @aiCredits.
  ///
  /// In en, this message translates to:
  /// **'AI by Google Gemini. The backend proxy keeps the API key off your phone.'**
  String get aiCredits;

  /// No description provided for @nativeLabel.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get nativeLabel;

  /// No description provided for @learningLabel.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learningLabel;

  /// No description provided for @interestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interestsLabel;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalLabel;

  /// No description provided for @timezoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezoneLabel;

  /// No description provided for @ageVerified.
  ///
  /// In en, this message translates to:
  /// **'18+ verified'**
  String get ageVerified;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedUsers;

  /// No description provided for @noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked.'**
  String get noBlockedUsers;

  /// No description provided for @resetDemo.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get resetDemo;

  /// No description provided for @resetDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Start the demo from scratch.'**
  String get resetDemoBody;

  /// No description provided for @resetDemoButton.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetDemoButton;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety center'**
  String get safetyTitle;

  /// No description provided for @safetyIntro.
  ///
  /// In en, this message translates to:
  /// **'BhashaBridge is for adults 18+. These rules keep practice kind and private.'**
  String get safetyIntro;

  /// No description provided for @safetyTip1Title.
  ///
  /// In en, this message translates to:
  /// **'Keep contact details private'**
  String get safetyTip1Title;

  /// No description provided for @safetyTip1Body.
  ///
  /// In en, this message translates to:
  /// **'Chat inside the app. Share your phone, email or address only when you fully trust someone.'**
  String get safetyTip1Body;

  /// No description provided for @safetyTip2Title.
  ///
  /// In en, this message translates to:
  /// **'Consent before recording'**
  String get safetyTip2Title;

  /// No description provided for @safetyTip2Body.
  ///
  /// In en, this message translates to:
  /// **'Calls and voice notes are never recorded without everyone saying yes.'**
  String get safetyTip2Body;

  /// No description provided for @safetyTip3Title.
  ///
  /// In en, this message translates to:
  /// **'Block and report'**
  String get safetyTip3Title;

  /// No description provided for @safetyTip3Body.
  ///
  /// In en, this message translates to:
  /// **'You can block or report anyone from a chat. Reports are private.'**
  String get safetyTip3Body;

  /// No description provided for @safetyTip4Title.
  ///
  /// In en, this message translates to:
  /// **'No minors'**
  String get safetyTip4Title;

  /// No description provided for @safetyTip4Body.
  ///
  /// In en, this message translates to:
  /// **'If you think someone is under 18, report them immediately.'**
  String get safetyTip4Body;

  /// No description provided for @safetyTip5Title.
  ///
  /// In en, this message translates to:
  /// **'Meet safely'**
  String get safetyTip5Title;

  /// No description provided for @safetyTip5Body.
  ///
  /// In en, this message translates to:
  /// **'If you meet in person, choose a public place and tell a friend.'**
  String get safetyTip5Body;

  /// No description provided for @aiSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI safety'**
  String get aiSafetyTitle;

  /// No description provided for @aiSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Mira is an AI. Google may use free-tier AI chats to improve its products, so never share personal details with the AI.'**
  String get aiSafetyBody;

  /// No description provided for @reportBlockNote.
  ///
  /// In en, this message translates to:
  /// **'In this MVP, reports are stored on your device. They go to the app owner once Firebase is connected.'**
  String get reportBlockNote;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'BhashaBridge keeps your data minimal.\n\nWhat we store: your display name, avatar, languages, level, interests, goal and time zone. In this MVP they stay on your device. When Firebase is connected, they are stored in your Firebase project under your account.\n\nAI chats: messages you send to Mira are forwarded through our backend to Google Gemini. The Gemini API key stays on the server and is never shipped in the app. On Google\'s free tier, prompts and responses may be used by Google to improve its products. Do not share personal details with the AI.\n\nVoice and video: calls happen peer-to-peer. Nobody may record a call without everyone\'s consent.\n\nYour rights: you can delete your account at any time from Profile → Delete account. This removes your local data immediately. Connected services are deleted with the same action.\n\nContact: privacy@bhashabridge.app (replace with your real address before launch).'**
  String get privacyBody;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'BhashaBridge is a language-exchange app for adults aged 18 and over.\n\nBe kind. Harassment, hate, spam, scams and sexual content are not allowed. Do not ask others for money or personal details.\n\nYou are responsible for what you share. Practice common sense: meet in public, tell a friend, and keep conversations inside the app until you trust someone.\n\nAI practice is provided by Google Gemini and may be unavailable or imperfect. It is not professional advice.\n\nWe may remove accounts that break these rules. You can delete your account at any time.\n\nThis is an MVP. Replace this text with a lawyer-reviewed policy before public launch.'**
  String get termsBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
