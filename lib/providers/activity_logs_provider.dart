import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_log.dart';
import 'firebase_provider.dart';

final activityLogsStreamProvider = StreamProvider<List<ActivityLog>>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.streamActivityLogs();
});

class ActivityLogsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> addLog(ActivityLog log) async {
    try {
      await ref.read(firebaseServiceProvider).addActivityLog(log);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteLog(String logId) async {
    try {
      await ref.read(firebaseServiceProvider).deleteActivityLog(logId);
    } catch (e) {
      rethrow;
    }
  }
}

final activityLogsProvider = NotifierProvider<ActivityLogsNotifier, void>(
  () => ActivityLogsNotifier(),
);
