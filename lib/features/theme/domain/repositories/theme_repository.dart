import '../entities/app_theme_mode.dart';

abstract interface class ThemeRepository {
  /// Synchronous so the first frame already uses the saved theme (no flash).
  AppThemeMode load();
  Future<void> save(AppThemeMode mode);
}
