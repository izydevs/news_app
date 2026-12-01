import '../../../../core/utils/result.dart';
import '../entities/article.dart';
import '../repositories/saved_articles_repository.dart';

class SaveArticle {
  const SaveArticle(this._repository);
  final SavedArticlesRepository _repository;

  Future<Result<void>> call(Article article) => _repository.save(article);
}
