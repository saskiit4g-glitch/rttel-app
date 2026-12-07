import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/city_selection_screen.dart';
import 'screens/home_screen.dart';
import 'services/app_settings_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.ummi.rattel.channel.audio',
      androidNotificationChannelName: 'تلاوة القرآن الكريم',
      androidNotificationOngoing: true,
    ).timeout(const Duration(seconds: 2));
  } catch (_) {}

  await AppSettingsService.loadAll();
  final prefs = await SharedPreferences.getInstance();
  final citySelectedOnce = prefs.getBool('city_selected_once') ?? false;

  runApp(RattelApp(showCityWelcome: !citySelectedOnce));
  _initBackgroundNotifications();
}

Future<void> _initBackgroundNotifications() async {
  try {
    await NotificationService.init();
    await NotificationService.rescheduleFromPreferences();
  } catch (_) {}
}

class RattelApp extends StatelessWidget {
  final bool showCityWelcome;

  const RattelApp({super.key, required this.showCityWelcome});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSettingsService.darkModeNotifier,
      builder: (_, isDark, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'رتّل',
          locale: const Locale('ar', 'SA'),
          supportedLocales: const [Locale('ar', 'SA')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFF075E54),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF075E54),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B141A),
            primaryColor: const Color(0xFF1F2C34),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF25D366),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: showCityWelcome
              ? const CitySelectionScreen(isFirstLaunch: true)
              : const HomeScreen(),
        );
      },
    );
  }
}
