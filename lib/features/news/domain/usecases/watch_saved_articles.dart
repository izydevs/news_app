import '../../../../core/utils/result.dart';
import '../entities/article.dart';
import '../repositories/saved_articles_repository.dart';

class WatchSavedArticles {
  const WatchSavedArticles(this._repository);
  final SavedArticlesRepository _repository;

  Stream<Result<List<Article>>> call() => _repository.watchSaved();
}
