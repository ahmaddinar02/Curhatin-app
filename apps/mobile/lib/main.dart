import 'package:flutter/material.dart';
import 'auth/landing_page_screens.dart';
import 'core/app_settings.dart';
import 'widgets/global_music_player.dart';

void main() {
  runApp(const CurhatinApp());
}

class CurhatinApp extends StatefulWidget {
  const CurhatinApp({super.key});

  @override
  State<CurhatinApp> createState() => _CurhatinAppState();
}

class _CurhatinAppState extends State<CurhatinApp> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppSettings.instance.refreshAutoTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Curhatin',
          navigatorKey: _navigatorKey,
          builder: (_, child) => GlobalMusicPlayer(
            navigatorKey: _navigatorKey,
            child: child!,
          ),
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          locale: settings.locale,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2B7AFC),
              brightness: Brightness.light,
            ),
            fontFamily: 'Poppins',
            textTheme: ThemeData.light().textTheme.apply(
              fontFamily: 'Poppins',
            ),
            primaryTextTheme: ThemeData.light().primaryTextTheme.apply(
              fontFamily: 'Poppins',
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1220),
            cardColor: const Color(0xFF132038),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2B7AFC),
              brightness: Brightness.dark,
              surface: const Color(0xFF132038),
            ),
            fontFamily: 'Poppins',
            textTheme: ThemeData.dark().textTheme.apply(
              fontFamily: 'Poppins',
            ),
            primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(
              fontFamily: 'Poppins',
            ),
          ),
          home: const LandingPage(),
        );
      },
    );
  }
}
