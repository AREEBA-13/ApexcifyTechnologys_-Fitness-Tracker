import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../models/activity_log.dart';
import '../models/daily_goal.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _deviceIdKey = 'device_id';
  String? _deviceId;

  FirebaseService() {
    // Enable offline persistence (#12)
    _firestore.settings = const Settings(persistenceEnabled: true);
  }

  Future<String> getDeviceId() async {
    if (_deviceId != null) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    _deviceId = prefs.getString(_deviceIdKey);
    if (_deviceId == null) {
      _deviceId = const Uuid().v4();
      await prefs.setString(_deviceIdKey, _deviceId!);
    }
    return _deviceId!;
  }

  // --- Profile ---
  Future<void> saveProfile(UserProfile profile) async {
    final deviceId = await getDeviceId();
    await _firestore.collection('users').doc(deviceId).set(profile.toMap());
  }

  Future<UserProfile?> getProfile() async {
    final deviceId = await getDeviceId();
    final doc = await _firestore.collection('users').doc(deviceId).get();
    if (doc.exists && doc.data() != null) {
      return UserProfile.fromMap(doc.data()!);
    }
    return null;
  }

  // --- Goals ---
  Future<void> saveGoals(DailyGoal goals) async {
    final deviceId = await getDeviceId();
    await _firestore.collection('goals').doc(deviceId).set(goals.toMap());
  }

  Future<DailyGoal?> getGoals() async {
    final deviceId = await getDeviceId();
    final doc = await _firestore.collection('goals').doc(deviceId).get();
    if (doc.exists && doc.data() != null) {
      return DailyGoal.fromMap(doc.data()!);
    }
    return null;
  }

  // --- Activity Logs ---
  Future<void> addActivityLog(ActivityLog log) async {
    final deviceId = await getDeviceId();
    await _firestore
        .collection('users')
        .doc(deviceId)
        .collection('logs')
        .doc(log.id)
        .set(log.toMap());
  }

  Future<void> deleteActivityLog(String logId) async {
    final deviceId = await getDeviceId();
    await _firestore
        .collection('users')
        .doc(deviceId)
        .collection('logs')
        .doc(logId)
        .delete();
  }

  Stream<List<ActivityLog>> streamActivityLogs() async* {
    final deviceId = await getDeviceId();
    yield* _firestore
        .collection('users')
        .doc(deviceId)
        .collection('logs')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ActivityLog.fromMap(doc.data()))
            .toList());
  }
}
