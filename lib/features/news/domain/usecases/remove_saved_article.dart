import '../../../../core/utils/result.dart';
import '../repositories/saved_articles_repository.dart';

class RemoveSavedArticle {
  const RemoveSavedArticle(this._repository);
  final SavedArticlesRepository _repository;

  Future<Result<void>> call(String url) => _repository.remove(url);
}
