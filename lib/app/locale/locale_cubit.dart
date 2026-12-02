import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the chosen language is remembered between launches.
abstract interface class LocaleStorage {
  String? read();
  Future<void> write(String languageCode);
}

class PrefsLocaleStorage implements LocaleStorage {
  const PrefsLocaleStorage(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'locale';

  @override
  String? read() => _prefs.getString(_key);

  @override
  Future<void> write(String languageCode) => _prefs.setString(_key, languageCode);
}

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._storage) : super(_initial(_storage));

  final LocaleStorage _storage;

  static const uzbek = Locale('uz');
  static const russian = Locale('ru');
  static const supported = [uzbek, russian];

  static Locale _initial(LocaleStorage storage) {
    final saved = storage.read();
    return supported.firstWhere((l) => l.languageCode == saved, orElse: () => uzbek);
  }

  Future<void> select(Locale locale) async {
    if (locale == state) return;
    emit(locale);
    await _storage.write(locale.languageCode);
  }
}
