import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.defaultType,
    this.avatarPath,
  });

  final SharedPreferencesAsync _prefs;

  bool dark;
  String? defaultType;
  String? avatarPath;

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setDefaultType(String? type) async {
    defaultType = type;
    notifyListeners();
    if (type == null) {
      await _prefs.remove('defaultType');
    } else {
      await _prefs.setString('defaultType', type);
    }
  }

  Future<void> setAvatarPath(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
