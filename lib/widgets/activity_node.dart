import 'package:flutter/material.dart';
import '../models/activity_log.dart';
import '../theme/app_theme.dart';
import 'progress_ring.dart';
import 'package:intl/intl.dart';

class ActivityNode extends StatelessWidget {
  final ActivityLog log;
  final double progress;

  const ActivityNode({
    Key? key,
    required this.log,
    required this.progress,
  }) : super(key: key);

  IconData _getIcon() {
    switch (log.type) {
      case 'steps':     return Icons.directions_walk;
      case 'workout':   return Icons.fitness_center;
      case 'calories':  return Icons.local_fire_department;
      case 'water':     return Icons.water_drop;
      case 'sleep':     return Icons.bedtime;
      case 'heartRate': return Icons.favorite;
      default:          return Icons.check_circle_outline;
    }
  }

  Color _getColor() {
    if (log.type == 'heartRate') {
      return AppTheme.heartRateZone(log.value);
    }
    switch (log.type) {
      case 'workout':
      case 'calories': return AppTheme.accentCoral;
      case 'water':    return AppTheme.accentSkyBlue;
      default:         return AppTheme.primaryTeal;
    }
  }

  String _getFormattedValue() {
    switch (log.type) {
      case 'steps':     return '${log.value.toInt()} steps';
      case 'workout':   return '${log.value.toInt()} min';
      case 'calories':  return '${log.value.toInt()} kcal';
      case 'water':     return '${log.value.toInt()} ml';
      case 'sleep':     return '${log.value.toStringAsFixed(1)} hrs';
      case 'heartRate': return '${log.value.toInt()} bpm';
      default:          return log.value.toString();
    }
  }

  String? _getSubtitle() {
    if (log.type == 'heartRate') {
      final bpm = log.value;
      if (bpm < 60) return 'Zone: Resting';
      if (bpm < 100) return 'Zone: Normal';
      if (bpm < 140) return 'Zone: Elevated';
      return 'Zone: High';
    }
    if (log.type == 'workout') {
      final parts = <String>[];
      if (log.notes != null && log.notes!.isNotEmpty) parts.add(log.notes!);
      if (log.intensity != null) parts.add(log.intensity!);
      if (log.duration != null) parts.add('${log.duration} min');
      return parts.isNotEmpty ? parts.join(' • ') : null;
    }
    return (log.notes != null && log.notes!.isNotEmpty) ? log.notes : null;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              ProgressRing(
                progress: progress,
                color: color,
                size: 48,
                child: Icon(_getIcon(), color: color, size: 24),
              ),
              Container(
                width: 2,
                height: 40,
                color: Colors.grey.shade200,
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        log.type == 'heartRate' ? 'HEART RATE' : log.type.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        DateFormat('hh:mm a').format(log.timestamp),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getFormattedValue(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  if (_getSubtitle() != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        _getSubtitle()!,
                        style: TextStyle(
                          fontSize: 13,
                          color: log.type == 'heartRate' ? color : AppTheme.textLight,
                          fontWeight: log.type == 'heartRate'
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
