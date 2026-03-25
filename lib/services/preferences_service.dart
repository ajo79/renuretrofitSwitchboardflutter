import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';

class WifiCredentials {
  const WifiCredentials({required this.ssid, required this.password});

  final String ssid;
  final String password;
}

class PreferencesService {
  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<String?> getDevice1Ip() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.keyDevice1Ip);
  }

  Future<String?> getDevice2Ip() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.keyDevice2Ip);
  }

  Future<void> setDevice1Ip(String ip) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.keyDevice1Ip, ip);
  }

  Future<void> setDevice2Ip(String ip) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.keyDevice2Ip, ip);
  }

  Future<void> saveWifiCredentials(String ssid, String password) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.keySsid, ssid);
    await prefs.setString(AppConstants.keyPassword, password);
  }

  Future<WifiCredentials> getWifiCredentials() async {
    final prefs = await _prefs;
    return WifiCredentials(
      ssid: prefs.getString(AppConstants.keySsid) ?? '',
      password: prefs.getString(AppConstants.keyPassword) ?? '',
    );
  }
}
