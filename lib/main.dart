import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/news/presentation/bloc/saved/saved_bloc.dart';
import 'features/news/presentation/pages/home_page.dart';
import 'features/theme/domain/entities/app_theme_mode.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  static const _seed = Color(0xFF1E5EFF);

  @override
  Widget build(BuildContext context) {
    // App-wide blocs sit above MaterialApp so every route shares them.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeBloc>()),
        BlocProvider(create: (_) => sl<SavedBloc>()..add(const SavedSubscriptionRequested())),
      ],
      child: BlocListener<SavedBloc, SavedState>(
        listenWhen: (_, curr) => curr.errorMessage != null,
        listener: (context, state) =>
            _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        child: BlocBuilder<ThemeBloc, AppThemeMode>(
          builder: (context, mode) => MaterialApp(
            title: 'News',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: _messengerKey,
            themeMode: mode.toThemeMode,
            theme: ThemeData(colorSchemeSeed: _seed, useMaterial3: true),
            darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: Brightness.dark, useMaterial3: true),
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}

final _messengerKey = GlobalKey<ScaffoldMessengerState>();
