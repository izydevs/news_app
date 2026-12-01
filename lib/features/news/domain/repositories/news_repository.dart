import '../../../../core/utils/result.dart';
import '../entities/article.dart';
import '../entities/news_category.dart';

abstract interface class NewsRepository {
  Future<Result<List<Article>>> getTopHeadlines(NewsCategory category);
  Future<Result<List<Article>>> searchNews(String query);
}
