import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/theme_repository.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._prefs);
  final SharedPreferences _prefs;

  static const _key = 'theme_mode';

  @override
  AppThemeMode load() {
    final name = _prefs.getString(_key);
    return AppThemeMode.values.asNameMap()[name] ?? AppThemeMode.system;
  }

  @override
  Future<void> save(AppThemeMode mode) => _prefs.setString(_key, mode.name);
}
