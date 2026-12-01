import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_app/core/error/exceptions.dart';
import 'package:news_app/core/error/failures.dart';
import 'package:news_app/core/utils/result.dart';
import 'package:news_app/features/news/data/datasources/news_remote_data_source.dart';
import 'package:news_app/features/news/data/models/article_model.dart';
import 'package:news_app/features/news/data/repositories/news_repository_impl.dart';
import 'package:news_app/features/news/domain/entities/news_category.dart';

class _MockRemote extends Mock implements NewsRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late NewsRepositoryImpl repo;
  const article = ArticleModel(title: 't', url: 'u', sourceName: 's');

  setUp(() {
    remote = _MockRemote();
    repo = NewsRepositoryImpl(remote);
  });

  test('returns Success with articles', () async {
    when(() => remote.getTopHeadlines(NewsCategory.general)).thenAnswer((_) async => [article]);
    final result = await repo.getTopHeadlines(NewsCategory.general);
    expect(result, isA<Success>());
    expect((result as Success).data, [article]);
  });

  test('maps network errors', () async {
    when(() => remote.searchNews('x')).thenThrow(const NetworkException());
    final result = await repo.searchNews('x');
    expect((result as Error).failure, isA<NetworkFailure>());
  });

  test('maps 401 / 403 / 500', () async {
    for (final (code, type) in [(401, UnauthorizedFailure), (403, RateLimitFailure), (500, ServerFailure)]) {
      when(() => remote.searchNews('x')).thenThrow(ServerException('boom', statusCode: code));
      final result = await repo.searchNews('x');
      expect((result as Error).failure.runtimeType, type);
    }
  });
}
