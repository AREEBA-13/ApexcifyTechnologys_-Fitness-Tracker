import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/splash_screen.dart';
import 'providers/profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCuEmEMPaV44p_YVdOHEYZcmgQMtBYE0QQ",
        appId: "1:195572512768:web:afbcbd5da32ca32e7bc0e5",
        messagingSenderId: "195572512768",
        projectId: "fitness-5862b",
        storageBucket: "fitness-5862b.firebasestorage.app",
        measurementId: "G-FKDPDSHP8E",
      ),
    );
  } catch (e) {
    debugPrint('Firebase init failed: $e');
  }

  runApp(const ProviderScope(child: FitnessApp()));
}

class FitnessApp extends ConsumerStatefulWidget {
  const FitnessApp({Key? key}) : super(key: key);

  @override
  ConsumerState<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends ConsumerState<FitnessApp> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return MaterialApp(
      title: 'Fitness Tracker',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _showSplash
          ? const SplashScreen()
          : profileAsync.when(
              data: (profile) => profile == null
                  ? const OnboardingScreen()
                  : const MainNavigation(),
              loading: () => const SplashScreen(),
              error: (_, __) => const MainNavigation(),
            ),
    );
  }
}
