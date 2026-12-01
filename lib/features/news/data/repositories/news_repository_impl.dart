import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/news_category.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_remote_data_source.dart';

class NewsRepositoryImpl implements NewsRepository {
  const NewsRepositoryImpl(this._remote);
  final NewsRemoteDataSource _remote;

  @override
  Future<Result<List<Article>>> getTopHeadlines(NewsCategory category) =>
      _guard(() => _remote.getTopHeadlines(category));

  @override
  Future<Result<List<Article>>> searchNews(String query) => _guard(() => _remote.searchNews(query));

  Future<Result<List<Article>>> _guard(Future<List<Article>> Function() call) async {
    try {
      return Success(await call());
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Error(switch (e.statusCode) {
        401 => const UnauthorizedFailure(),
        403 || 429 => const RateLimitFailure(),
        _ => ServerFailure(e.message),
      });
    }
  }
}
