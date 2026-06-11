import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/daily_goal.dart';
import 'firebase_provider.dart';

class GoalsNotifier extends AsyncNotifier<DailyGoal?> {
  @override
  Future<DailyGoal?> build() async {
    return ref.read(firebaseServiceProvider).getGoals();
  }

  Future<void> saveGoals(DailyGoal goals) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(firebaseServiceProvider).saveGoals(goals);
      return goals;
    });
  }
}

final goalsProvider = AsyncNotifierProvider<GoalsNotifier, DailyGoal?>(
  () => GoalsNotifier(),
);
