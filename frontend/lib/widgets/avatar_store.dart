import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AvatarKind { initials, preset, photo }

/// What a person picked as their picture: nothing (their initials), one of the
/// ready made avatars, or a photo from their device.
class AvatarChoice {
  const AvatarChoice.initials()
      : kind = AvatarKind.initials,
        preset = null,
        photo = null;

  const AvatarChoice.preset(String id)
      : kind = AvatarKind.preset,
        preset = id,
        photo = null;

  const AvatarChoice.photo(Uint8List bytes)
      : kind = AvatarKind.photo,
        preset = null,
        photo = bytes;

  final AvatarKind kind;
  final String? preset;
  final Uint8List? photo;
}

/// Keeps each person's picture on this device (one choice per user id), and
/// tells the screen when it changes. The picture is not sent to the server, so
/// it does not follow the person to another phone or computer.
class AvatarStore {
  AvatarStore._();

  static final Map<int, AvatarChoice> _choices = <int, AvatarChoice>{};

  /// Goes up each time a picture changes, so every avatar on screen repaints.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static AvatarChoice of(int userId) =>
      _choices[userId] ?? const AvatarChoice.initials();

  static String _key(int userId, String part) => 'avatar_${userId}_$part';

  /// Reads the saved picture of this user. Call it once after login.
  static Future<void> load(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final kind = prefs.getString(_key(userId, 'kind'));
      if (kind == 'preset') {
        final id = prefs.getString(_key(userId, 'preset'));
        if (id != null) _choices[userId] = AvatarChoice.preset(id);
      } else if (kind == 'photo') {
        final data = prefs.getString(_key(userId, 'photo'));
        if (data != null) _choices[userId] = AvatarChoice.photo(base64Decode(data));
      }
      changes.value++;
    } catch (_) {
      // Storage is not available: the initials stay.
    }
  }

  /// Saves a ready made avatar. Returns false if it could not be saved.
  static Future<bool> setPreset(int userId, String presetId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(userId, 'kind'), 'preset');
      await prefs.setString(_key(userId, 'preset'), presetId);
      await prefs.remove(_key(userId, 'photo'));
      _choices[userId] = AvatarChoice.preset(presetId);
      changes.value++;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Saves a photo. Returns false if it could not be saved.
  static Future<bool> setPhoto(int userId, Uint8List bytes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(userId, 'kind'), 'photo');
      await prefs.setString(_key(userId, 'photo'), base64Encode(bytes));
      await prefs.remove(_key(userId, 'preset'));
      _choices[userId] = AvatarChoice.photo(bytes);
      changes.value++;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Goes back to the initials.
  static Future<void> clear(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(userId, 'kind'));
      await prefs.remove(_key(userId, 'preset'));
      await prefs.remove(_key(userId, 'photo'));
    } catch (_) {
      // Nothing saved, nothing to remove.
    }
    _choices.remove(userId);
    changes.value++;
  }
}
