import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/profile_provider.dart';
import '../providers/goals_provider.dart';
import '../models/user_profile.dart';
import '../models/daily_goal.dart';
import '../theme/app_theme.dart';
import 'main_navigation.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _gender = 'Male';
  bool _isSaving = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    final profile = UserProfile(
      name: _nameController.text.isNotEmpty ? _nameController.text : 'User',
      age: int.tryParse(_ageController.text) ?? 25,
      weight: double.tryParse(_weightController.text) ?? 70,
      height: double.tryParse(_heightController.text) ?? 67,
      gender: _gender,
    );
    final goals = DailyGoal(
      steps: 10000,
      calories: profile.recommendedCalories,
      workouts: 1,
      water: 2000,
    );

    await ref.read(profileProvider.notifier).saveProfile(profile);
    await ref.read(goalsProvider.notifier).saveGoals(goals);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainNavigation(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: List.generate(3, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 8),
                  width: i == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _currentPage
                        ? AppTheme.primaryTeal
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _welcomePage(),
                  _profilePage(),
                  _goalsPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcomePage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          const Text('🏃', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 24),
          const Text(
            'Welcome to\nFitness Tracker',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Track your steps, workouts, water, sleep, and more — all in one place.',
            style: TextStyle(fontSize: 16, color: AppTheme.textLight, height: 1.6),
          ),
          const Spacer(),
          _nextButton('Get Started', _nextPage),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _profilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell us about\nyourself',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This helps us personalise your calorie goals.',
            style: TextStyle(color: AppTheme.textLight),
          ),
          const SizedBox(height: 32),
          _inputField(_nameController, 'Your name', TextInputType.name),
          _inputField(_ageController, 'Age', TextInputType.number),
          _inputField(_weightController, 'Weight (kg)',
              const TextInputType.numberWithOptions(decimal: true)),
          _inputField(_heightController, 'Height (inches)',
              const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: InputDecoration(
              labelText: 'Gender',
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            items: ['Male', 'Female', 'Other']
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) { if (v != null) setState(() => _gender = v); },
          ),
          const SizedBox(height: 32),
          _nextButton('Continue', _nextPage),
        ],
      ),
    );
  }

  Widget _goalsPage() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "You're all set! 🎉",
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'We\'ve set smart daily goals based on your profile.\nYou can always adjust them in the Profile tab.',
            style: TextStyle(color: AppTheme.textLight, height: 1.6),
          ),
          const Spacer(),
          _goalSummaryTile('🚶 Daily Steps', '10,000 steps'),
          _goalSummaryTile('💧 Daily Water', '2,000 ml'),
          _goalSummaryTile('🔥 Calorie Goal', 'Based on your BMR'),
          const Spacer(),
          _isSaving
              ? const Center(child: CircularProgressIndicator())
              : _nextButton('Start Tracking!', _finish),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _goalSummaryTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8, offset: const Offset(0, 3))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(color: AppTheme.primaryTeal, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _nextButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryTeal,
          foregroundColor: AppTheme.surface,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 6,
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _inputField(
      TextEditingController ctrl, String label, TextInputType type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppTheme.surface,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }
}
