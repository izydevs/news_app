import 'package:dio/dio.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/news_category.dart';
import '../models/article_model.dart';

abstract interface class NewsRemoteDataSource {
  Future<List<ArticleModel>> getTopHeadlines(NewsCategory category);
  Future<List<ArticleModel>> searchNews(String query);
}

class GNewsRemoteDataSource implements NewsRemoteDataSource {
  const GNewsRemoteDataSource(this._dio);
  final Dio _dio;

  @override
  Future<List<ArticleModel>> getTopHeadlines(NewsCategory category) =>
      _get('/top-headlines', {'category': category.name});

  @override
  Future<List<ArticleModel>> searchNews(String query) =>
      _get('/search', {'q': query, 'sortby': 'publishedAt'});

  Future<List<ArticleModel>> _get(String path, Map<String, dynamic> params) async {
    if (!ApiConfig.hasApiKey) {
      throw const ServerException('Missing API key', statusCode: 401);
    }
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {
          'lang': ApiConfig.language,
          'country': ApiConfig.country,
          'max': ApiConfig.pageSize,
          ...params,
        },
      );
      final articles = response.data?['articles'] as List<dynamic>? ?? const [];
      return articles
          .whereType<Map<String, dynamic>>()
          .map(ArticleModel.fromJson)
          .where((a) => a.title.isNotEmpty && a.url.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          throw const NetworkException();
        default:
          throw ServerException(_errorMessage(e), statusCode: e.response?.statusCode);
      }
    }
  }

  /// GNews errors look like {"errors": ["..."]} or {"errors": {"key": "..."}}.
  String _errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['errors'] != null) {
      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) return errors.first.toString();
      if (errors is Map && errors.isNotEmpty) return errors.values.first.toString();
    }
    return e.message ?? 'Something went wrong';
  }
}
