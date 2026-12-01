import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_app/core/error/failures.dart';
import 'package:news_app/core/utils/result.dart';
import 'package:news_app/features/news/domain/entities/article.dart';
import 'package:news_app/features/news/domain/entities/news_category.dart';
import 'package:news_app/features/news/domain/usecases/get_top_headlines.dart';
import 'package:news_app/features/news/domain/usecases/search_news.dart';
import 'package:news_app/features/news/presentation/bloc/articles_state.dart';
import 'package:news_app/features/news/presentation/bloc/headlines/headlines_bloc.dart';
import 'package:news_app/features/news/presentation/bloc/search/search_bloc.dart';

class _MockHeadlines extends Mock implements GetTopHeadlines {}

class _MockSearch extends Mock implements SearchNews {}

void main() {
  const articles = [Article(title: 't', url: 'u', sourceName: 's')];
  const newer = [Article(title: 'new', url: 'u2', sourceName: 's')];
  late _MockHeadlines headlines;
  late _MockSearch search;

  setUp(() {
    headlines = _MockHeadlines();
    search = _MockSearch();
  });

  group('HeadlinesBloc', () {
    blocTest<HeadlinesBloc, ArticlesState>(
      'Requested emits loading then loaded',
      setUp: () =>
          when(() => headlines(NewsCategory.sports)).thenAnswer((_) async => const Success(articles)),
      build: () => HeadlinesBloc(headlines, NewsCategory.sports),
      act: (b) => b.add(const HeadlinesRequested()),
      expect: () => const [ArticlesLoading(), ArticlesLoaded(articles)],
    );

    blocTest<HeadlinesBloc, ArticlesState>(
      'Requested emits failure message',
      setUp: () =>
          when(() => headlines(NewsCategory.sports)).thenAnswer((_) async => const Error(RateLimitFailure())),
      build: () => HeadlinesBloc(headlines, NewsCategory.sports),
      act: (b) => b.add(const HeadlinesRequested()),
      expect: () => [const ArticlesLoading(), ArticlesFailure(const RateLimitFailure().message)],
    );

    blocTest<HeadlinesBloc, ArticlesState>(
      'Refreshed keeps the list (no spinner) and completes its completer',
      setUp: () => when(() => headlines(NewsCategory.sports)).thenAnswer((_) async => const Success(newer)),
      build: () => HeadlinesBloc(headlines, NewsCategory.sports),
      seed: () => const ArticlesLoaded(articles),
      act: (b) async {
        final event = HeadlinesRefreshed();
        b.add(event);
        await event.completer.future;
      },
      expect: () => const [ArticlesLoaded(newer)],
    );
  });

  group('SearchBloc', () {
    blocTest<SearchBloc, ArticlesState>(
      'blank query resets without calling the API',
      build: () => SearchBloc(search),
      seed: () => const ArticlesLoaded(articles),
      act: (b) => b.add(const SearchSubmitted('   ')),
      expect: () => const [ArticlesInitial()],
      verify: (_) => verifyNever(() => search(any())),
    );

    blocTest<SearchBloc, ArticlesState>(
      'Submitted emits results',
      setUp: () => when(() => search('nifty')).thenAnswer((_) async => const Success(articles)),
      build: () => SearchBloc(search),
      act: (b) => b.add(const SearchSubmitted('nifty')),
      expect: () => const [ArticlesLoading(), ArticlesLoaded(articles)],
    );

    late Completer<Result<List<Article>>> slow;
    blocTest<SearchBloc, ArticlesState>(
      'a newer search cancels the older one, whose late result is ignored',
      setUp: () {
        slow = Completer();
        when(() => search('old')).thenAnswer((_) => slow.future);
        when(() => search('new')).thenAnswer((_) async => const Success(newer));
      },
      build: () => SearchBloc(search),
      act: (b) async {
        b.add(const SearchSubmitted('old'));
        await Future<void>.delayed(Duration.zero);
        b.add(const SearchSubmitted('new'));
        await Future<void>.delayed(Duration.zero);
        slow.complete(const Success(articles)); // arrives late
        await Future<void>.delayed(Duration.zero);
      },
      // Loading is emitted once: Bloc skips a state equal to the current one.
      expect: () => const [ArticlesLoading(), ArticlesLoaded(newer)],
    );

    blocTest<SearchBloc, ArticlesState>(
      'Cleared resets to initial',
      build: () => SearchBloc(search),
      seed: () => const ArticlesLoaded(articles),
      act: (b) => b.add(const SearchCleared()),
      expect: () => const [ArticlesInitial()],
    );
  });
}
