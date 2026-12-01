import '../../../../core/utils/result.dart';
import '../entities/article.dart';

abstract interface class SavedArticlesRepository {
  /// Saved articles, newest first; emits again after every save or remove.
  Stream<Result<List<Article>>> watchSaved();
  Future<Result<bool>> isSaved(String url);
  Future<Result<void>> save(Article article);
  Future<Result<void>> remove(String url);
}
