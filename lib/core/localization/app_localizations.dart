import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Map<String, String> _strings = {};

  Future<bool> load() async {
    final jsonString = await rootBundle.loadString(
      'lib/core/localization/l10n/${locale.languageCode}.json',
    );
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    _strings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
    return true;
  }

  String translate(String key) => _strings[key] ?? key;

  // ── App ──────────────────────────────────────────────────────────────────
  String get appName => translate('appName');
  String get appTagline => translate('appTagline');

  // ── Onboarding ───────────────────────────────────────────────────────────
  String get onboarding1Title => translate('onboarding1Title');
  String get onboarding1Subtitle => translate('onboarding1Subtitle');
  String get onboarding2Title => translate('onboarding2Title');
  String get onboarding2Subtitle => translate('onboarding2Subtitle');
  String get onboarding3Title => translate('onboarding3Title');
  String get onboarding3Subtitle => translate('onboarding3Subtitle');

  // ── Welcome ──────────────────────────────────────────────────────────────
  String get welcomeTitle => translate('welcomeTitle');
  String get welcomeSubtitle => translate('welcomeSubtitle');
  String get createAccount => translate('createAccount');
  String get alreadyHaveAccount => translate('alreadyHaveAccount');
  String get login => translate('login');

  // ── Auth ─────────────────────────────────────────────────────────────────
  String get createAccountTitle => translate('createAccountTitle');
  String get enterFullName => translate('enterFullName');
  String get enterEmail => translate('enterEmail');
  String get continueBtn => translate('continueBtn');
  String get orDivider => translate('orDivider');
  String get continueWithGoogle => translate('continueWithGoogle');
  String get loginWithGoogle => translate('loginWithGoogle');
  String get privacyTerms => translate('privacyTerms');
  String get privacyTermsPrefix => translate('privacyTermsPrefix');
  String get privacyTermsLink => translate('privacyTermsLink');
  String get createPasswordTitle => translate('createPasswordTitle');
  String get enterPassword => translate('enterPassword');
  String get confirmPassword => translate('confirmPassword');
  String get loginTitle => translate('loginTitle');
  String get enterEmailAddress => translate('enterEmailAddress');
  String get enterPasswordField => translate('enterPasswordField');
  String get forgotPassword => translate('forgotPassword');
  String get loginBtn => translate('loginBtn');
  String get newUser => translate('newUser');
  String get createAnAccount => translate('createAnAccount');

  // ── Account Success ──────────────────────────────────────────────────────
  String get accountSuccessTitle => translate('accountSuccessTitle');
  String get accountSuccessSubtitle => translate('accountSuccessSubtitle');
  String get letsGo => translate('letsGo');
  String get goBack => translate('goBack');

  // ── Questions ────────────────────────────────────────────────────────────
  String get questionChildNameTitle => translate('questionChildNameTitle');
  String get questionChildNameSubtitle => translate('questionChildNameSubtitle');
  String get fullName => translate('fullName');
  String get nickname => translate('nickname');
  String get optional => translate('optional');
  String get questionChildAgeTitle => translate('questionChildAgeTitle');
  String get questionChildAgeSubtitle => translate('questionChildAgeSubtitle');
  String get enterAge => translate('enterAge');
  String get selectBuddyTitle => translate('selectBuddyTitle');
  String get selectBuddySubtitle => translate('selectBuddySubtitle');
  String get selectedBuddyNote => translate('selectedBuddyNote');

  // ── Home ─────────────────────────────────────────────────────────────────
  String get child => translate('child');
  String get family => translate('family');

  // ── Dashboard ────────────────────────────────────────────────────────────
  String get everydayBasics => translate('everydayBasics');
  String get builtMemory => translate('builtMemory');
  String get iCanSense => translate('iCanSense');
  String get gamesCount => translate('gamesCount');
  String get numbersInAction => translate('numbersInAction');
  String get communicate => translate('communicate');
  String get decisionMaking => translate('decisionMaking');

  // ── Modules ──────────────────────────────────────────────────────────────
  String get rememberPattern => translate('rememberPattern');
  String get matchPieces => translate('matchPieces');
  String get learnNumbers => translate('learnNumbers');
  String get matchNumbers => translate('matchNumbers');
  String get learnEmotions => translate('learnEmotions');
  String get matchEmotions => translate('matchEmotions');

  // ── Game ─────────────────────────────────────────────────────────────────
  String get startOver => translate('startOver');
  String get home => translate('home');
  String get nextLevel => translate('nextLevel');
  String get tryAgain => translate('tryAgain');

  // ── Parent Dashboard ─────────────────────────────────────────────────────
  String get pdParentBadge       => translate('pdParentBadge');
  String get pdOverview          => translate('pdOverview');
  String get pdProgress          => translate('pdProgress');
  String get pdReports           => translate('pdReports');
  String get pdSettings          => translate('pdSettings');
  String get pdParentDashboard   => translate('pdParentDashboard');
  String get pdActiveStreak      => translate('pdActiveStreak');
  String get pdDays              => translate('pdDays');
  String get pdMinThisWeek       => translate('pdMinThisWeek');
  String get pdOverall           => translate('pdOverall');
  String get pdCompleted         => translate('pdCompleted');
  String get pdTotalTime         => translate('pdTotalTime');
  String get pdSessions          => translate('pdSessions');
  String get pdMin               => translate('pdMin');
  String get pdDoneLabel         => translate('pdDoneLabel');
  String get pdLearningProgress  => translate('pdLearningProgress');
  String get pdSeeAll            => translate('pdSeeAll');
  String get pdThisWeek          => translate('pdThisWeek');
  String get pdTotal             => translate('pdTotal');
  String get pdAvgDay            => translate('pdAvgDay');
  String get pdTapCategory       => translate('pdTapCategory');
  String get pdSessionsUnit      => translate('pdSessionsUnit');
  String get pdSkillsUnit        => translate('pdSkillsUnit');
  String get pdComplete          => translate('pdComplete');
  String get pdMinutesPerDay     => translate('pdMinutesPerDay');
  String get pdWeek              => translate('pdWeek');
  String get pdMonth             => translate('pdMonth');
  String get pdThisWeekSub       => translate('pdThisWeekSub');
  String get pdMinutes           => translate('pdMinutes');
  String get pdBestDay           => translate('pdBestDay');
  String get pdBestDayValue      => translate('pdBestDayValue');
  String get pdBestDayMin        => translate('pdBestDayMin');
  String get pdCompletion        => translate('pdCompletion');
  String get pdTasksFinished     => translate('pdTasksFinished');
  String get pdByCategory        => translate('pdByCategory');
  String get pdInsights          => translate('pdInsights');
  List<String> get pdInsightsList => [
    translate('pdInsight1'),
    translate('pdInsight2'),
    translate('pdInsight3'),
  ];

  // ── Category names (looked up by id) ─────────────────────────────────────
  String catLabel(String id) {
    switch (id) {
      case 'everyday': return translate('catEverydayBasics');
      case 'comm':     return translate('catCommunication');
      case 'learning': return translate('catBasicLearning');
      case 'decision': return translate('catDecisionMaking');
      default:         return id;
    }
  }

  // ── Skill names (looked up by English name) ───────────────────────────────
  String skillName(String name) {
    const keys = {
      'Morning Routine':    'skillMorningRoutine',
      'Dressing & Hygiene': 'skillDressingHygiene',
      'Meal Times':         'skillMealTimes',
      'Tidying Up':         'skillTidyingUp',
      'Greetings':          'skillGreetings',
      'Asking for Help':    'skillAskingForHelp',
      'Expressing Feelings':'skillExpressingFeelings',
      'Turn Taking':        'skillTurnTaking',
      'Numbers 1–10':       'skillNumbers110',
      'Colors & Shapes':    'skillColorsShapes',
      'Letters A–Z':        'skillLettersAZ',
      'Simple Words':       'skillSimpleWords',
      'Simple Choices':     'skillSimpleChoices',
      'Yes / No':           'skillYesNo',
      'Problem Solving':    'skillProblemSolving',
      'Planning Steps':     'skillPlanningSteps',
      'Learn Numbers':      'skillLearnNumbers',
      'Match Numbers':      'skillMatchNumbers',
      'Learn Emotions':     'skillLearnEmotions',
      'Match Emotions':     'skillMatchEmotions',
      'Remember Pattern':   'skillRememberPattern',
      'Social Interaction': 'skillSocialInteraction',
      'Danger Detection':   'skillDangerDetection',
      'Emotion Control':    'skillEmotionControl',
      'Daily Life Decisions':'skillDailyLifeDecisions',
    };
    final key = keys[name];
    return key != null ? translate(key) : name;
  }

  // ── Day names (looked up by English abbreviation) ─────────────────────────
  String dayName(String day) {
    switch (day) {
      case 'Mon': return translate('dayMon');
      case 'Tue': return translate('dayTue');
      case 'Wed': return translate('dayWed');
      case 'Thu': return translate('dayThu');
      case 'Fri': return translate('dayFri');
      case 'Sat': return translate('daySat');
      case 'Sun': return translate('daySun');
      default:    return day;
    }
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ur'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
