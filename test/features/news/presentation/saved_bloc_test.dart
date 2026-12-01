import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_app/core/error/failures.dart';
import 'package:news_app/core/utils/result.dart';
import 'package:news_app/features/news/domain/entities/article.dart';
import 'package:news_app/features/news/domain/usecases/remove_saved_article.dart';
import 'package:news_app/features/news/domain/usecases/save_article.dart';
import 'package:news_app/features/news/domain/usecases/watch_saved_articles.dart';
import 'package:news_app/features/news/presentation/bloc/saved/saved_bloc.dart';

class _MockWatch extends Mock implements WatchSavedArticles {}

class _MockSave extends Mock implements SaveArticle {}

class _MockRemove extends Mock implements RemoveSavedArticle {}

void main() {
  const a = Article(title: 'A', url: 'https://a', sourceName: 's');
  late _MockWatch watch;
  late _MockSave save;
  late _MockRemove remove;
  late StreamController<Result<List<Article>>> db;

  setUpAll(() => registerFallbackValue(a));

  setUp(() {
    watch = _MockWatch();
    save = _MockSave();
    remove = _MockRemove();
    db = StreamController();
    when(() => watch()).thenAnswer((_) => db.stream);
  });

  SavedBloc build() => SavedBloc(watch, save, remove);

  blocTest<SavedBloc, SavedState>(
    'mirrors the database stream',
    build: build,
    act: (b) async {
      b.add(const SavedSubscriptionRequested());
      db.add(const Success([]));
      await Future<void>.delayed(Duration.zero);
      db.add(const Success([a]));
    },
    expect: () => const [
      SavedState(status: SavedStatus.ready),
      SavedState(status: SavedStatus.ready, articles: [a]),
    ],
  );

  blocTest<SavedBloc, SavedState>(
    'toggle saves an unsaved article',
    setUp: () => when(() => save(any())).thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => const SavedState(status: SavedStatus.ready),
    act: (b) => b.add(const SavedToggled(a)),
    expect: () => const <SavedState>[],
    verify: (_) {
      verify(() => save(a)).called(1);
      verifyNever(() => remove(any()));
    },
  );

  blocTest<SavedBloc, SavedState>(
    'toggle removes a saved article',
    setUp: () => when(() => remove(a.url)).thenAnswer((_) async => const Success(null)),
    build: build,
    seed: () => const SavedState(status: SavedStatus.ready, articles: [a]),
    act: (b) => b.add(const SavedToggled(a)),
    verify: (_) => verify(() => remove(a.url)).called(1),
  );

  blocTest<SavedBloc, SavedState>(
    'a failed save surfaces an error message',
    setUp: () => when(() => save(any())).thenAnswer((_) async => const Error(CacheFailure())),
    build: build,
    seed: () => const SavedState(status: SavedStatus.ready),
    act: (b) => b.add(const SavedToggled(a)),
    expect: () => [SavedState(status: SavedStatus.ready, errorMessage: const CacheFailure().message)],
  );
}
