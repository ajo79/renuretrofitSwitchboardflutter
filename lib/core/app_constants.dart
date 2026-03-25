class AppConstants {
  static const String appName = 'SmartSwitchboard';

  static const String devicePrefs = 'DevicePrefs';
  static const String wifiPrefs = 'WifiPrefs';

  static const String keyDevice1Ip = 'device1_ip';
  static const String keyDevice2Ip = 'device2_ip';
  static const String keySsid = 'ssid';
  static const String keyPassword = 'password';

  static const int commandPort = 12345;
  static const int statusPort = 12346;
  static const int otaPort = 12347;

  static const Duration pingInterval = Duration(seconds: 5);
  static const Duration statusPollInterval = Duration(seconds: 2);
  static const Duration pingTimeout = Duration(seconds: 2);
  static const Duration socketTimeout = Duration(seconds: 5);

  static const String macDevice1 = 'C4:CC:37:A0:01:6F';
  static const String macDevice2 = 'C4:CC:37:A0:01:1F';

  static const String bleServiceUuid = 'f0debc9a-7856-3412-1234-56789abcdef0';
  static const String bleSsidUuid = 'f1debc9a-7856-3412-1234-56789abcdef1';
  static const String blePassUuid = 'f2debc9a-7856-3412-1234-56789abcdef2';
  static const String bleIpUuid = 'f3debc9a-7856-3412-1234-56789abcdef3';
}
