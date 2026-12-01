import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/usecases/get_theme_mode.dart';
import '../../domain/usecases/set_theme_mode.dart';

part 'theme_event.dart';

/// State is the chosen [AppThemeMode]; it starts with the saved value.
class ThemeBloc extends Bloc<ThemeEvent, AppThemeMode> {
  ThemeBloc(GetThemeMode getThemeMode, this._setThemeMode) : super(getThemeMode()) {
    on<ThemeModeChanged>((event, emit) async {
      emit(event.mode); // update the UI first, then persist
      await _setThemeMode(event.mode);
    });
  }

  final SetThemeMode _setThemeMode;
}

extension AppThemeModeX on AppThemeMode {
  ThemeMode get toThemeMode => switch (this) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}
