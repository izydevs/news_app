import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../bloc/theme_bloc.dart';

/// App-bar button: pick System, Light or Dark.
class ThemeMenuButton extends StatelessWidget {
  const ThemeMenuButton({super.key});

  static const _options = {
    AppThemeMode.system: ('System', Icons.brightness_auto_outlined),
    AppThemeMode.light: ('Light', Icons.light_mode_outlined),
    AppThemeMode.dark: ('Dark', Icons.dark_mode_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ThemeBloc>().state;
    return PopupMenuButton<AppThemeMode>(
      tooltip: 'Theme',
      icon: Icon(_options[current]!.$2),
      initialValue: current,
      onSelected: (mode) => context.read<ThemeBloc>().add(ThemeModeChanged(mode)),
      itemBuilder: (_) => [
        for (final MapEntry(key: mode, value: (label, icon)) in _options.entries)
          CheckedPopupMenuItem(
            value: mode,
            checked: mode == current,
            child: Row(children: [Icon(icon, size: 20), const SizedBox(width: 12), Text(label)]),
          ),
      ],
    );
  }
}
