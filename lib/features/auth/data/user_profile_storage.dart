import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustcart/features/auth/domain/entities/user_profile.dart';

/// Persists user profile details locally per Firebase `uid`.
///
/// Swap this class with Cloud Firestore / a REST API when ready.
class UserProfileStorage {
  const UserProfileStorage();

  static const String _keyPrefix = 'trustcart_profile_';

  Future<UserProfile?> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix$uid');
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_keyPrefix${profile.uid}',
      jsonEncode(profile.toJson()),
    );
  }

  /// Removes all locally stored profile records (useful for testing).
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_keyPrefix)).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
