import 'package:shared_preferences/shared_preferences.dart';

/// Which camera a scanner screen uses on this device.
///
/// A reception phone points its back camera at the card; a kiosk tablet
/// standing on the desk faces the members, so it needs the front camera.
/// The choice is remembered per screen.
abstract interface class ScannerCameraStorage {
  /// `true` = front camera; `null` = never chosen on this device.
  bool? usesFront(String screen);
  Future<void> setUsesFront(String screen, {required bool front});
}

class PrefsScannerCameraStorage implements ScannerCameraStorage {
  const PrefsScannerCameraStorage(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String screen) => 'scanner_front_$screen';

  @override
  bool? usesFront(String screen) => _prefs.getBool(_key(screen));

  @override
  Future<void> setUsesFront(String screen, {required bool front}) => _prefs.setBool(_key(screen), front);
}
