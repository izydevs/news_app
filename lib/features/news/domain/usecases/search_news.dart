import '../../../../core/utils/result.dart';
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class SearchNews {
  const SearchNews(this._repository);
  final NewsRepository _repository;

  Future<Result<List<Article>>> call(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value(const Success([]));
    return _repository.searchNews(trimmed);
  }
}
