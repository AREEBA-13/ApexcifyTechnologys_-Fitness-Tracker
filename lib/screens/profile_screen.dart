import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/profile_provider.dart';
import '../providers/goals_provider.dart';
import '../providers/activity_logs_provider.dart';
import '../models/user_profile.dart';
import '../models/daily_goal.dart';
import '../models/activity_log.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _profileFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _selectedGender = 'Male';

  final _stepsController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _waterController = TextEditingController();

  bool _profileLoaded = false;
  bool _goalsLoaded = false;

  static const genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  void _loadProfileData(UserProfile profile) {
    if (!_profileLoaded) {
      _nameController.text = profile.name;
      _ageController.text = profile.age.toString();
      _weightController.text = profile.weight.toString();
      _heightController.text = profile.height.toString();
      _selectedGender =
          genders.contains(profile.gender) ? profile.gender : 'Male';
      _profileLoaded = true;
    }
  }

  void _loadGoalsData(DailyGoal goals) {
    if (!_goalsLoaded) {
      _stepsController.text = goals.steps.toString();
      _caloriesController.text = goals.calories.toString();
      _waterController.text = goals.water.toString();
      _goalsLoaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final goalsAsync = ref.watch(goalsProvider);

    profileAsync.whenData((p) {
      if (p != null) _loadProfileData(p);
    });
    goalsAsync.whenData((g) {
      if (g != null) _loadGoalsData(g);
    });

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Profile & Goals'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryTeal,
          labelColor: AppTheme.primaryTeal,
          unselectedLabelColor: AppTheme.textLight,
          tabs: const [
            Tab(text: 'Profile'),
            Tab(text: 'Goals'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(profileAsync),
          _buildGoalsTab(goalsAsync),
          _buildHistoryTab(),
        ],
      ),
    );
  }

  // ─── Profile Tab ───
  Widget _buildProfileTab(AsyncValue profileAsync) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          profileAsync.when(
            data: (profile) {
              // Show BMI card if profile exists with valid data
              return Column(
                children: [
                  if (profile != null) _buildBmiCard(profile),
                  _profileForm(),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) =>
                _friendlyError('Could not load profile', () {
              ref.invalidate(profileProvider);
            }),
          ),
        ],
      ),
    );
  }

  // ─── BMI Card ───
  Widget _buildBmiCard(UserProfile profile) {
    final heightM = (profile.height * 2.54) / 100;
    if (heightM <= 0 || profile.weight <= 0) return const SizedBox.shrink();

    final bmi = profile.weight / (heightM * heightM);

    String category;
    Color categoryColor;
    if (bmi < 18.5) {
      category = 'Underweight';
      categoryColor = AppTheme.accentSkyBlue;
    } else if (bmi < 25) {
      category = 'Normal';
      categoryColor = AppTheme.primaryTeal;
    } else if (bmi < 30) {
      category = 'Overweight';
      categoryColor = const Color(0xFFFFCA28);
    } else {
      category = 'Obese';
      categoryColor = AppTheme.accentCoral;
    }

    // Normalize BMI to 0-1 scale (range 15-40)
    final bmiNormalized = ((bmi - 15) / 25).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // BMI circle
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: bmi),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: categoryColor.withValues(alpha: 0.12),
                    ),
                    child: Center(
                      child: Text(
                        value.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Body Mass Index',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.textLight)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: categoryColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // BMI bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: bmiNormalized),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(categoryColor),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('15',
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey.shade400)),
              Text('40',
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey.shade400)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Profile Form with Validation ───
  Widget _profileForm() {
    return Form(
      key: _profileFormKey,
      child: Column(
        children: [
          // Avatar
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
              child: const Icon(Icons.person,
                  size: 48, color: AppTheme.primaryTeal),
            ),
          ),
          const SizedBox(height: 24),
          _buildTextField(
            _nameController,
            'Full Name',
            TextInputType.name,
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Name is required';
              return null;
            },
          ),
          _buildTextField(
            _ageController,
            'Age',
            TextInputType.number,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Age is required';
              final age = int.tryParse(val);
              if (age == null || age < 1 || age > 120) {
                return 'Enter a valid age (1-120)';
              }
              return null;
            },
          ),
          _buildTextField(
            _weightController,
            'Weight (kg)',
            const TextInputType.numberWithOptions(decimal: true),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Weight is required';
              final w = double.tryParse(val);
              if (w == null || w <= 0) return 'Enter a valid weight';
              return null;
            },
          ),
          _buildTextField(
            _heightController,
            'Height (inches)',
            const TextInputType.numberWithOptions(decimal: true),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Height is required';
              final h = double.tryParse(val);
              if (h == null || h <= 0) return 'Enter a valid height';
              return null;
            },
          ),
          // Gender dropdown
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedGender,
              decoration: InputDecoration(
                labelText: 'Gender',
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: genders
                  .map((g) =>
                      DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedGender = val);
              },
            ),
          ),
          const SizedBox(height: 16),
          _saveButton('Save Profile', _saveProfile),
        ],
      ),
    );
  }

  Widget _buildGoalsTab(AsyncValue goalsAsync) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      child: goalsAsync.when(
        data: (_) => _goalsForm(),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _friendlyError('Could not load goals', () {
          ref.invalidate(goalsProvider);
        }),
      ),
    );
  }

  Widget _goalsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Set your daily targets',
            style: TextStyle(color: AppTheme.textLight, fontSize: 14)),
        const SizedBox(height: 20),
        _goalTile('Daily Steps', _stepsController, 'e.g. 10000',
            Icons.directions_walk),
        _goalTile('Calories to burn (kcal)', _caloriesController,
            'e.g. 500', Icons.local_fire_department),
        _goalTile('Daily Water (ml)', _waterController, 'e.g. 2000',
            Icons.water_drop),
        const SizedBox(height: 16),
        _saveButton('Save Goals', _saveGoals),
      ],
    );
  }

  Widget _goalTile(String label, TextEditingController ctrl, String hint,
      IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppTheme.primaryTeal),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: AppTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    final logsAsync = ref.watch(activityLogsStreamProvider);
    return logsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text('No activities logged yet',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 16)),
              ],
            ),
          );
        }

        // Group by date
        final Map<String, List> grouped = {};
        for (var log in logs) {
          final key = DateFormat('EEEE, MMM d').format(log.timestamp);
          grouped.putIfAbsent(key, () => []).add(log);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    entry.key,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryTeal,
                        fontSize: 13),
                  ),
                ),
                ...entry.value.map((log) => _historyTile(log)),
                const Divider(height: 24),
              ],
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => _friendlyError('Could not load history', () {
        ref.invalidate(activityLogsStreamProvider);
      }),
    );
  }

  Widget _historyTile(ActivityLog log) {
    final icons = {
      'steps': Icons.directions_walk,
      'workout': Icons.fitness_center,
      'calories': Icons.local_fire_department,
      'water': Icons.water_drop,
      'sleep': Icons.bedtime,
      'heartRate': Icons.favorite,
    };
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
        child: Icon(icons[log.type] ?? Icons.circle,
            color: AppTheme.primaryTeal, size: 18),
      ),
      title: Text(
        '${log.type == 'heartRate' ? 'Heart Rate' : log.type[0].toUpperCase() + log.type.substring(1)}: ${log.value.toInt()}',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: log.notes != null && log.notes!.isNotEmpty
          ? Text(log.notes!, style: const TextStyle(fontSize: 12))
          : null,
      trailing: Text(
        DateFormat('hh:mm a').format(log.timestamp),
        style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
      ),
    );
  }

  Widget _friendlyError(String message, VoidCallback onRetry) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off,
              size: 56, color: AppTheme.accentCoral),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppTheme.textLight, fontSize: 15)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryTeal,
              side: const BorderSide(color: AppTheme.primaryTeal),
            ),
          ),
        ],
      ),
    );
  }

  void _saveProfile() {
    if (!_profileFormKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();
    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text) ?? 0,
      weight: double.tryParse(_weightController.text) ?? 0,
      height: double.tryParse(_heightController.text) ?? 0,
      gender: _selectedGender,
    );
    ref.read(profileProvider.notifier).saveProfile(profile);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile saved!'),
        backgroundColor: AppTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _saveGoals() {
    HapticFeedback.mediumImpact();
    final goals = DailyGoal(
      steps: int.tryParse(_stepsController.text) ?? 10000,
      calories: int.tryParse(_caloriesController.text) ?? 500,
      workouts: 1,
      water: int.tryParse(_waterController.text) ?? 2000,
    );
    ref.read(goalsProvider.notifier).saveGoals(goals);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Goals saved!'),
        backgroundColor: AppTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    TextInputType type, {
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppTheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _saveButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
        child: Text(label,
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
