import 'package:equatable/equatable.dart';

class Article extends Equatable {
  const Article({
    required this.title,
    required this.url,
    required this.sourceName,
    this.description,
    this.content,
    this.imageUrl,
    this.publishedAt,
  });

  final String title;
  final String url;
  final String sourceName;
  final String? description;
  final String? content;
  final String? imageUrl;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [title, url, sourceName, description, content, imageUrl, publishedAt];
}
