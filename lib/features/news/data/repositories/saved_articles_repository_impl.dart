import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/article.dart';
import '../../domain/repositories/saved_articles_repository.dart';
import '../datasources/saved_articles_local_data_source.dart';
import '../models/article_model.dart';

class SavedArticlesRepositoryImpl implements SavedArticlesRepository {
  const SavedArticlesRepositoryImpl(this._local);
  final SavedArticlesLocalDataSource _local;

  @override
  Stream<Result<List<Article>>> watchSaved() async* {
    try {
      await for (final articles in _local.watchAll()) {
        yield Success(articles);
      }
    } on CacheException catch (e) {
      yield Error(CacheFailure(e.message));
    }
  }

  @override
  Future<Result<bool>> isSaved(String url) => _guard(() => _local.isSaved(url));

  @override
  Future<Result<void>> save(Article article) => _guard(() => _local.save(ArticleModel.fromEntity(article)));

  @override
  Future<Result<void>> remove(String url) => _guard(() => _local.remove(url));

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on CacheException {
      return const Error(CacheFailure());
    }
  }
}
