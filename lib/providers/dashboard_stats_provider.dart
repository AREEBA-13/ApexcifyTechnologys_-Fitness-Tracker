import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'activity_logs_provider.dart';
import 'profile_provider.dart';

class DashboardStats {
  final double todaySteps;
  final double todayCalories;
  final double todayWater;
  final double todayDistanceKm;
  final int streak;
  final List<double> weeklySteps;

  DashboardStats({
    this.todaySteps = 0,
    this.todayCalories = 0,
    this.todayWater = 0,
    this.todayDistanceKm = 0,
    this.streak = 0,
    List<double>? weeklySteps,
  }) : weeklySteps = weeklySteps ?? List.filled(7, 0);
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final logsAsync = ref.watch(activityLogsStreamProvider);
  final profileAsync = ref.watch(profileProvider);

  return logsAsync.maybeWhen(
    data: (logs) {
      final now = DateTime.now();

      // Today's totals
      final todayLogs = logs.where((log) =>
        log.timestamp.year == now.year &&
        log.timestamp.month == now.month &&
        log.timestamp.day == now.day
      ).toList();

      double steps = 0, calories = 0, water = 0;
      for (var log in todayLogs) {
        if (log.type == 'steps') steps += log.value;
        if (log.type == 'calories') calories += log.value;
        if (log.type == 'water') water += log.value;
      }

      // Weekly steps (Mon=0..Sun=6)
      final weeklySteps = List.filled(7, 0.0);
      final monday = now.subtract(Duration(days: now.weekday - 1));
      for (var log in logs) {
        if (log.type != 'steps') continue;
        final dayOffset = log.timestamp.difference(
          DateTime(monday.year, monday.month, monday.day),
        ).inDays;
        if (dayOffset >= 0 && dayOffset < 7) {
          weeklySteps[dayOffset] += log.value;
        }
      }

      // Streak: consecutive days with activity ending today/yesterday
      int streak = 0;
      final uniqueDays = <String>{};
      for (var log in logs) {
        final d = log.timestamp;
        uniqueDays.add('${d.year}-${d.month}-${d.day}');
      }
      for (int i = 0; i < 365; i++) {
        final day = now.subtract(Duration(days: i));
        final key = '${day.year}-${day.month}-${day.day}';
        if (uniqueDays.contains(key)) {
          streak++;
        } else {
          break;
        }
      }

      // Distance from profile
      double distanceKm = 0;
      profileAsync.whenData((profile) {
        if (profile != null) {
          distanceKm = profile.stepsToKm(steps);
        }
      });

      return DashboardStats(
        todaySteps: steps,
        todayCalories: calories,
        todayWater: water,
        todayDistanceKm: distanceKm,
        streak: streak,
        weeklySteps: weeklySteps,
      );
    },
    orElse: () => DashboardStats(),
  );
});
