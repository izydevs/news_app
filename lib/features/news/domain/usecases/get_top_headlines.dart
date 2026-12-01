import '../../../../core/utils/result.dart';
import '../entities/article.dart';
import '../entities/news_category.dart';
import '../repositories/news_repository.dart';

class GetTopHeadlines {
  const GetTopHeadlines(this._repository);
  final NewsRepository _repository;

  Future<Result<List<Article>>> call(NewsCategory category) => _repository.getTopHeadlines(category);
}
