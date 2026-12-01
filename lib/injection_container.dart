import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'core/database/app_database.dart';
import 'core/network/dio_client.dart';
import 'features/news/data/datasources/news_remote_data_source.dart';
import 'features/news/data/datasources/saved_articles_local_data_source.dart';
import 'features/news/data/repositories/news_repository_impl.dart';
import 'features/news/data/repositories/saved_articles_repository_impl.dart';
import 'features/news/domain/entities/news_category.dart';
import 'features/news/domain/repositories/news_repository.dart';
import 'features/news/domain/repositories/saved_articles_repository.dart';
import 'features/news/domain/usecases/get_top_headlines.dart';
import 'features/news/domain/usecases/remove_saved_article.dart';
import 'features/news/domain/usecases/save_article.dart';
import 'features/news/domain/usecases/search_news.dart';
import 'features/news/domain/usecases/watch_saved_articles.dart';
import 'features/news/presentation/bloc/headlines/headlines_bloc.dart';
import 'features/news/presentation/bloc/saved/saved_bloc.dart';
import 'features/news/presentation/bloc/search/search_bloc.dart';
import 'features/theme/data/repositories/theme_repository_impl.dart';
import 'features/theme/domain/repositories/theme_repository.dart';
import 'features/theme/domain/usecases/get_theme_mode.dart';
import 'features/theme/domain/usecases/set_theme_mode.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Presentation
  sl.registerFactoryParam<HeadlinesBloc, NewsCategory, void>((category, _) => HeadlinesBloc(sl(), category));
  sl.registerFactory(() => SearchBloc(sl()));
  sl.registerFactory(() => SavedBloc(sl(), sl(), sl()));
  sl.registerFactory(() => ThemeBloc(sl(), sl()));

  // Domain
  sl.registerLazySingleton(() => GetTopHeadlines(sl()));
  sl.registerLazySingleton(() => SearchNews(sl()));
  sl.registerLazySingleton(() => WatchSavedArticles(sl()));
  sl.registerLazySingleton(() => SaveArticle(sl()));
  sl.registerLazySingleton(() => RemoveSavedArticle(sl()));
  sl.registerLazySingleton(() => GetThemeMode(sl()));
  sl.registerLazySingleton(() => SetThemeMode(sl()));

  // Data
  sl.registerLazySingleton<NewsRepository>(() => NewsRepositoryImpl(sl()));
  sl.registerLazySingleton<NewsRemoteDataSource>(() => GNewsRemoteDataSource(sl()));
  sl.registerLazySingleton<SavedArticlesRepository>(() => SavedArticlesRepositoryImpl(sl()));
  sl.registerLazySingleton<SavedArticlesLocalDataSource>(() => SqfliteSavedArticlesDataSource(sl()));
  sl.registerLazySingleton<ThemeRepository>(() => ThemeRepositoryImpl(sl()));

  // Core
  sl.registerLazySingleton(buildDio);
  sl.registerSingleton<Database>(await AppDatabase.open());
  sl.registerSingleton<SharedPreferences>(await SharedPreferences.getInstance());
}
