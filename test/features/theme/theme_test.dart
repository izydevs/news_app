import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:news_app/features/theme/domain/entities/app_theme_mode.dart';
import 'package:news_app/features/theme/domain/usecases/get_theme_mode.dart';
import 'package:news_app/features/theme/domain/usecases/set_theme_mode.dart';
import 'package:news_app/features/theme/presentation/bloc/theme_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ThemeRepositoryImpl> repoWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return ThemeRepositoryImpl(await SharedPreferences.getInstance());
  }

  test('defaults to system, and ignores unknown stored values', () async {
    expect((await repoWith({})).load(), AppThemeMode.system);
    expect((await repoWith({'theme_mode': 'purple'})).load(), AppThemeMode.system);
  });

  test('save then load round-trips', () async {
    final repo = await repoWith({});
    await repo.save(AppThemeMode.dark);
    expect(repo.load(), AppThemeMode.dark);
  });

  late ThemeRepositoryImpl repo;
  blocTest<ThemeBloc, AppThemeMode>(
    'starts with the saved mode, emits and persists a change',
    setUp: () async => repo = await repoWith({'theme_mode': 'light'}),
    build: () => ThemeBloc(GetThemeMode(repo), SetThemeMode(repo)),
    verify: (b) => expect(repo.load(), AppThemeMode.dark),
    act: (b) => b.add(const ThemeModeChanged(AppThemeMode.dark)),
    expect: () => [AppThemeMode.dark],
  );
}
