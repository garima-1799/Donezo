
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileViewModel extends ChangeNotifier {
  static const String _nameKey = 'profile_name';
  static const String _taglineKey = 'profile_tagline';
  static const String _notificationsKey = 'notifications_enabled';

  String _name = 'Your Name';
  String _tagline = 'Building better habits, one day at a time.';
  bool _notificationsEnabled = true;
  bool _isLoading = true;

  String get name => _name;
  String get tagline => _tagline;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isLoading => _isLoading;

  ProfileViewModel() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    _name = prefs.getString(_nameKey) ?? 'Your Name';
    _tagline = prefs.getString(_taglineKey) ??
        'Building better habits, one day at a time.';
    _notificationsEnabled =
        prefs.getBool(_notificationsKey) ?? true;

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String tagline,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    _name = name.trim().isEmpty ? 'Your Name' : name.trim();
    _tagline = tagline.trim();

    await prefs.setString(_nameKey, _name);
    await prefs.setString(_taglineKey, _tagline);

    notifyListeners();
  }

  Future<void> setNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    _notificationsEnabled = enabled;

    await prefs.setBool(_notificationsKey, enabled);

    notifyListeners();
  }
}
