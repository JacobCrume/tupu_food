import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  static final Settings _instance = Settings._internal();
  late final SharedPreferences _prefs;

  String? _cookie;
  String? _qrCode;

  // Private constructor
  Settings._internal();

  // Factory constructor to return the singleton instance
  factory Settings() {
    return _instance;
  }

  // Load settings from SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _cookie = _prefs.getString('cookie');
    _qrCode = _prefs.getString('qrCode');
  }

  set cookie(String? value) {
    _cookie = value;
    if (value != null) {
      _prefs.setString('cookie', value);
    } else {
      _prefs.remove('cookie');
    }
  }

  String? get cookie => _cookie;

  set qrCode(String? value) {
    _qrCode = value;
    if (value != null) {
      _prefs.setString('qrCode', value);
    } else {
      _prefs.remove('qrCode');
    }
  }

  String? get qrCode => _qrCode;
}