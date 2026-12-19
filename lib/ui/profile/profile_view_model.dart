import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileViewModel extends ChangeNotifier {
  static const String _nameKey = 'profile_name';
  static const String _taglineKey = 'profile_tagline';
  static const String _bioKey = 'profile_bio';
  static const String _photoBytesKey = 'profile_photo_base64';
  static const String _notificationsKey = 'notifications_enabled';
  String _name = 'Your Name';
  String _tagline = 'Building better habits, one day at a time.';
  String _bio = '';
  Uint8List? _photoBytes;
  bool _notificationsEnabled = false;
  bool _isLoading = true;

  String get name => _name;
  String get tagline => _tagline;
  String get bio => _bio;
  Uint8List? get photoBytes => _photoBytes;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isLoading => _isLoading;

  ProfileViewModel() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? 'Your Name';
    _tagline =
        prefs.getString(_taglineKey) ??
        'Building better habits, one day at a time.';
    _bio = prefs.getString(_bioKey) ?? _tagline;
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? false;

    final encodedPhoto = prefs.getString(_photoBytesKey);
    if (encodedPhoto != null) {
      try {
        _photoBytes = base64Decode(encodedPhoto);
      } catch (_) {
        _photoBytes = null;
      }
    }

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
    _bio = _tagline;

    await prefs.setString(_nameKey, _name);
    await prefs.setString(_taglineKey, _tagline);
    await prefs.setString(_bioKey, _bio);
    notifyListeners();
  }

  Future<void> pickProfilePhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 600,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final prefs = await SharedPreferences.getInstance();

    _photoBytes = bytes;
    await prefs.setString(_photoBytesKey, base64Encode(bytes));
    notifyListeners();
  }

  Future<void> setNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = enabled;
    await prefs.setBool(_notificationsKey, enabled);
    notifyListeners();
  }
}
