import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api/api_client.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
      this._prefs, {
        required this._dark,
        this._city,
        this._avatarPath,
        required this.host,
        required this.api,
      });

  final SharedPreferencesAsync _prefs;
  final ApiClient api;
  bool _dark;
  String? _city;
  String? _avatarPath;
  String host;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatar(String? path) async {
    _avatarPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove('avatarPath');
    } else {
      await _prefs.setString('avatarPath', path);
    }
  }

  Future<void> setHost(String value) async {
    host = value;
    api.host = value;
    notifyListeners();
    await _prefs.setString('apiHost', value);
  }
}