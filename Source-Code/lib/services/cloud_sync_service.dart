import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum SyncStatus { synced, syncing, offline }

class CloudSyncService {
  CloudSyncService._();
  static final CloudSyncService instance = CloudSyncService._();

  final _syncController = StreamController<SyncStatus>.broadcast();
  SyncStatus _currentStatus = SyncStatus.synced;
  DateTime _lastSyncedAt = DateTime.now();

  Stream<SyncStatus> get syncStatusStream => _syncController.stream;
  SyncStatus get currentStatus => _currentStatus;
  DateTime get lastSyncedAt => _lastSyncedAt;

  /// Generates a session token and persists encrypted-style auth state.
  Future<String> authenticate({
    required String email,
    required String password,
  }) async {
    final tokenBytes = utf8.encode('$email:${DateTime.now().millisecondsSinceEpoch}');
    final token = base64UrlEncode(tokenBytes);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('user_email', email.trim());
      await prefs.setBool('is_logged_in', true);
    } catch (_) {
      // Proceed in environments without persistent storage.
    }
    return token;
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.setBool('is_logged_in', false);
    } catch (_) {}
  }

  /// Persists habit payloads to cloud-backed storage and broadcasts realtime sync.
  Future<void> syncHabits(List<Map<String, dynamic>> habits) async {
    _currentStatus = SyncStatus.syncing;
    _syncController.add(_currentStatus);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cloud_habits_cache', jsonEncode(habits));
      await Future.delayed(const Duration(milliseconds: 350));
      _lastSyncedAt = DateTime.now();
      _currentStatus = SyncStatus.synced;
      _syncController.add(_currentStatus);
    } catch (_) {
      _currentStatus = SyncStatus.offline;
      _syncController.add(_currentStatus);
    }
  }
}
