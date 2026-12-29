import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_tic_tac_toe/screens/home_screen/home_screen.dart';
import 'package:ultimate_tic_tac_toe/data/pref_keys.dart';
import 'package:ultimate_tic_tac_toe/controllers/ad_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/audio_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/consent_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/stats_controller.dart';
import 'package:ultimate_tic_tac_toe/services/startup.dart';

import 'firebase_options.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  textTheme: GoogleFonts.latoTextTheme(ThemeData.light().textTheme),
  colorSchemeSeed: Colors.teal,
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  textTheme: GoogleFonts.latoTextTheme(ThemeData.dark().textTheme),
  colorSchemeSeed: Colors.teal,
);

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _logUncaughtErrors();

  // Each service starts on its own, so the game always opens: without online
  // play if Firebase fails, without sound if the audio device fails.
  await runStartupStep(
    'Firebase',
    () =>
        Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
  );

  final audioController = AudioController();
  await runStartupStep('Sound', audioController.initialize);
  await runStartupStep('Ad setting', AdController().initialize);
  await runStartupStep('Statistics', StatsController().initialize);

  runApp(ProviderScope(child: App(audioController: audioController)));

  // Ads stay off until Google's consent service allows them.
  unawaited(ConsentController.instance.gatherConsent());
}

/// Logs errors that no code caught, so they show up in `adb logcat` with a
/// stack trace instead of passing silently.
void _logUncaughtErrors() {
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    developer.log(
      'Uncaught Flutter error',
      name: 'App',
      level: 1000,
      error: details.exception,
      stackTrace: details.stack,
    );
    previousOnError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    developer.log(
      'Uncaught error',
      name: 'App',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };
}

class App extends StatefulWidget {
  const App({required this.audioController, super.key});

  final AudioController audioController;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late ThemeMode themeMode;
  late SharedPreferences prefs;
  bool isLoading = true;

  Future<void> _loadPrefs() async {
    prefs = await SharedPreferences.getInstance();
    final themeModeIndex = prefs.getInt(PrefKeys.themeMode);
    switch (themeModeIndex) {
      case 0:
        themeMode = ThemeMode.light;
        break;
      case 1:
        themeMode = ThemeMode.dark;
        break;
      case 2:
        themeMode = ThemeMode.system;
        break;
      default:
        themeMode = ThemeMode.light;
        break;
    }

    setState(() {
      isLoading = false;
    });
  }

  bool _checkFirstLogin(SharedPreferences prefs) {
    return prefs.getBool(PrefKeys.firstLogin) ?? true;
  }

  void _savePrefs() async {
    prefs = await SharedPreferences.getInstance();

    switch (themeMode) {
      case ThemeMode.light:
        prefs.setInt(PrefKeys.themeMode, 0);
        break;
      case ThemeMode.dark:
        prefs.setInt(PrefKeys.themeMode, 1);
        break;
      case ThemeMode.system:
        prefs.setInt(PrefKeys.themeMode, 2);
        break;
    }
  }

  void changeThemeMode(ThemeMode newThemeMode) {
    setState(() {
      themeMode = newThemeMode;
    });
    _savePrefs();
  }

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return MaterialApp(
      title: "Tic Tac Toe",
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      home: HomeScreen(
        onChangeThemeMode: changeThemeMode,
        themeMode: themeMode,
        showWelcomeDialog: _checkFirstLogin(prefs),
      ),
      navigatorKey: navigatorKey,
      scrollBehavior: AppScrollBehavior(),
    );
  }
}
