import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/navigation/main_navigation.dart';
import 'core/services/notification_service.dart';
import 'features/settings/presentation/splash_screen.dart';
import 'features/settings/presentation/onboarding_screen.dart';
import 'features/settings/providers/profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Failed to load .env file: $e");
  }

  // Pre-initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Initialize Notification Service
  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint("Failed to initialize NotificationService: $e");
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const FinaraApp(),
    ),
  );
}

class FinaraApp extends ConsumerWidget {
  const FinaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Finara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppHomeManager(),
    );
  }
}

class AppHomeManager extends ConsumerStatefulWidget {
  const AppHomeManager({super.key});

  @override
  ConsumerState<AppHomeManager> createState() => _AppHomeManagerState();
}

class _AppHomeManagerState extends ConsumerState<AppHomeManager> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final username = ref.watch(usernameProvider);

    if (_showSplash) {
      return const SplashScreen();
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: username == null || username.isEmpty
          ? const OnboardingScreen(key: ValueKey('onboarding'))
          : const MainNavigation(key: ValueKey('main')),
    );
  }
}
