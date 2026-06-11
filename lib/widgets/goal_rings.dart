import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'progress_ring.dart';

class GoalRings extends StatelessWidget {
  final double steps;
  final double stepsGoal;
  final double calories;
  final double caloriesGoal;
  final double water;
  final double waterGoal;

  const GoalRings({
    Key? key,
    required this.steps,
    required this.stepsGoal,
    required this.calories,
    required this.caloriesGoal,
    required this.water,
    required this.waterGoal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildRing('Steps', steps, stepsGoal, AppTheme.primaryTeal,
              Icons.directions_walk),
          _buildRing('Calories', calories, caloriesGoal, AppTheme.accentCoral,
              Icons.local_fire_department),
          _buildRing('Water', water, waterGoal, AppTheme.accentSkyBlue,
              Icons.water_drop),
        ],
      ),
    );
  }

  Widget _buildRing(
      String label, double current, double goal, Color color, IconData icon) {
    final progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProgressRing(
          progress: progress,
          color: color,
          size: 72,
          strokeWidth: 6,
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress * 100),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return Text(
              '${value.toInt()}%',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            );
          },
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textLight,
          ),
        ),
      ],
    );
  }
}
