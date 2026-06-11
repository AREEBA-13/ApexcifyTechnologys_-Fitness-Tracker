import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/activity_logs_provider.dart';
import '../models/activity_log.dart';
import '../theme/app_theme.dart';

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'steps';
  final _valueController = TextEditingController();
  final _notesController = TextEditingController();
  final _durationController = TextEditingController();
  String _selectedIntensity = 'Medium';

  final List<String> _activityTypes = [
    'steps', 'workout', 'calories', 'water', 'sleep', 'heartRate'
  ];

  final List<String> _intensityLevels = ['Low', 'Medium', 'High'];

  final _typeIcons = {
    'steps': Icons.directions_walk,
    'workout': Icons.fitness_center,
    'calories': Icons.local_fire_department,
    'water': Icons.water_drop,
    'sleep': Icons.bedtime,
    'heartRate': Icons.favorite,
  };

  @override
  void dispose() {
    _valueController.dispose();
    _notesController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  String _getValueLabel() {
    switch (_selectedType) {
      case 'steps':     return 'Steps count';
      case 'workout':   return 'Calories burned (kcal)';
      case 'calories':  return 'Calories (kcal)';
      case 'water':     return 'Water intake (ml)';
      case 'sleep':     return 'Hours of sleep';
      case 'heartRate': return 'Heart rate (bpm)';
      default:          return 'Value';
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'steps':     return 'Steps';
      case 'workout':   return 'Workout';
      case 'calories':  return 'Calories';
      case 'water':     return 'Water';
      case 'sleep':     return 'Sleep';
      case 'heartRate': return 'Heart Rate';
      default:          return type;
    }
  }

  void _submitLog() async {
    if (_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();

      final log = ActivityLog(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        type: _selectedType,
        value: double.parse(_valueController.text),
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        duration: _selectedType == 'workout' && _durationController.text.isNotEmpty
            ? int.tryParse(_durationController.text)
            : null,
        intensity: _selectedType == 'workout' ? _selectedIntensity : null,
      );

      try {
        await ref.read(activityLogsProvider.notifier).addLog(log);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Activity logged successfully!'),
              backgroundColor: AppTheme.primaryTeal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          _valueController.clear();
          _notesController.clear();
          _durationController.clear();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to log activity. Check your connection.'),
              backgroundColor: AppTheme.accentCoral,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _submitLog,
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Log Activity')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Activity type selector — chips with icons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _activityTypes.map((type) {
                  final selected = _selectedType == type;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedType = type);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryTeal : AppTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppTheme.primaryTeal : Colors.grey.shade300,
                        ),
                        boxShadow: selected ? [
                          BoxShadow(
                            color: AppTheme.primaryTeal.withValues(alpha: 0.3),
                            blurRadius: 8, offset: const Offset(0, 3),
                          )
                        ] : [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _typeIcons[type] ?? Icons.circle,
                            size: 16,
                            color: selected ? Colors.white : AppTheme.textLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getTypeLabel(type),
                            style: TextStyle(
                              color: selected ? Colors.white : AppTheme.textDark,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Value input
              TextFormField(
                controller: _valueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _getValueLabel(),
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter a value';
                  if (double.tryParse(val) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Workout-specific fields
              if (_selectedType == 'workout') ...[
                TextFormField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Duration (minutes)',
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedIntensity,
                  decoration: InputDecoration(
                    labelText: 'Intensity',
                    filled: true,
                    fillColor: AppTheme.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _intensityLevels.map((level) {
                    return DropdownMenuItem(value: level, child: Text(level));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedIntensity = val);
                  },
                ),
                const SizedBox(height: 16),
              ],

              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: _selectedType == 'workout'
                      ? 'Workout type (e.g., Running, Yoga)'
                      : 'Notes (optional)',
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _submitLog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: const Text(
                  'Save Activity',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
