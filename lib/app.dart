// import 'package:flutter/material.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'core/localization/app_localizations.dart';
// import 'core/providers/language_provider.dart';
// import 'core/theme/app_theme.dart';
// import 'package:provider/provider.dart';
// import 'features/splash/splash_screen.dart';
// import 'features/modules/built_memory/games/match_pieces/utils/game_state.dart';
// import 'package:google_fonts/google_fonts.dart';

// class HopeLearnApp extends StatefulWidget {
//   const HopeLearnApp({super.key});

//   @override
//   State<HopeLearnApp> createState() => _HopeLearnAppState();
// }

// class _HopeLearnAppState extends State<HopeLearnApp> {
//   final LanguageProvider _languageProvider = LanguageProvider();

//   @override
//   void initState() {
//     super.initState();
//     _languageProvider.loadSavedLanguage();
//     _languageProvider.addListener(_onLanguageChange);
//   }

//   void _onLanguageChange() => setState(() {});

//   @override
//   void dispose() {
//     _languageProvider.removeListener(_onLanguageChange);
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return LanguageScope(
//       provider: _languageProvider,
//       child: ScreenUtilInit(
//         // Design frame — standard modern phone (390 × 844 pt)
//         designSize: const Size(390, 844),
//         minTextAdapt: true,
//         splitScreenMode: true,
//         builder: (_, __) => ChangeNotifierProvider(
//           create: (_) => GameState(),
//           child: MaterialApp(
//             title: 'HopeLearn',
//             debugShowCheckedModeBanner: false,
//             theme: AppTheme.light.copyWith(
//               textTheme: GoogleFonts.cherryBombOneTextTheme(),
//             ),
//             locale: _languageProvider.locale,
//             supportedLocales: const [
//               Locale('en'),
//               Locale('ur'),
//             ],
//             localizationsDelegates: const [
//               AppLocalizations.delegate,
//               GlobalMaterialLocalizations.delegate,
//               GlobalWidgetsLocalizations.delegate,
//               GlobalCupertinoLocalizations.delegate,
//             ],
//             home: const SplashScreen(),
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// InheritedWidget so any screen can call LanguageScope.of(context)
// class LanguageScope extends InheritedWidget {
//   const LanguageScope({
//     super.key,
//     required this.provider,
//     required super.child,
//   });

//   final LanguageProvider provider;

//   static LanguageProvider of(BuildContext context) {
//     return context
//         .dependOnInheritedWidgetOfExactType<LanguageScope>()!
//         .provider;
//   }

//   @override
//   bool updateShouldNotify(LanguageScope old) =>
//       old.provider.locale != provider.locale;
// }

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/language_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'features/modules/built_memory/games/match_pieces/utils/game_state.dart';

class HopeLearnApp extends StatefulWidget {
  const HopeLearnApp({super.key});

  @override
  State<HopeLearnApp> createState() => _HopeLearnAppState();
}

class _HopeLearnAppState extends State<HopeLearnApp> {
  final LanguageProvider _languageProvider = LanguageProvider();

  @override
  void initState() {
    super.initState();
    _languageProvider.loadSavedLanguage();
    _languageProvider.addListener(_onLanguageChange);
  }

  void _onLanguageChange() => setState(() {});

  @override
  void dispose() {
    _languageProvider.removeListener(_onLanguageChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      provider: _languageProvider,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, __) => ChangeNotifierProvider(
          create: (_) => GameState(),
          child: MaterialApp(
            title: 'HopeLearn',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: _languageProvider.locale,
            supportedLocales: const [Locale('en'), Locale('ur')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}

/// InheritedWidget so any screen can call LanguageScope.of(context)
class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.provider,
    required super.child,
  });

  final LanguageProvider provider;

  static LanguageProvider of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LanguageScope>()!
        .provider;
  }

  @override
  bool updateShouldNotify(LanguageScope old) =>
      old.provider.locale != provider.locale;
}
