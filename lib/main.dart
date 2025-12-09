import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

// Import your screens
import 'src/screens/splash/splash_screen.dart';
import 'src/screens/auth/login_screen.dart';
import 'src/screens/auth/register_screen.dart';
import 'src/screens/dashboard/main_dashboard_screen.dart';
import 'src/screens/settings/settings_screen.dart';
import 'src/l10n/app_localizations.dart';
import 'src/providers/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase before anything else
  await Firebase.initializeApp();

  // ✅ (Optional) Clear saved login info when app starts — for testing only
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('isLoggedIn'); // remove if you want persistent login
  await prefs.remove('userId');

  // ✅ Get login status
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(ProviderScope(child: MyApp(isLoggedIn: isLoggedIn)));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme(bool value) {
    setState(() {
      _isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final selectedLanguage = ref.watch(languageProvider);

        return MaterialApp(
          title: 'E-Referral System',
          debugShowCheckedModeBanner: false,
          locale: selectedLanguage.locale,
          supportedLocales: const [
            Locale('en', ''), // English
            Locale('sw', ''), // Kiswahili
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.blue,
            brightness: Brightness.dark,
          ),

          // 👇 Always start at splash screen
          initialRoute: '/splash',

          // 👇 Define routes
          routes: {
            '/splash': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/dashboard': (context) => const MainDashboardScreen(),
            '/settings': (context) => const SettingsScreen(),
          },

          // 👇 Handle unknown routes gracefully
          onUnknownRoute: (settings) =>
              MaterialPageRoute(builder: (context) => const SplashScreen()),
        );
      },
    );
  }
}
