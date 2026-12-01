import '../../domain/entities/article.dart';

/// JSON mapping for one item of GNews' `articles` array.
class ArticleModel extends Article {
  const ArticleModel({
    required super.title,
    required super.url,
    required super.sourceName,
    super.description,
    super.content,
    super.imageUrl,
    super.publishedAt,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    final source = json['source'];
    return ArticleModel(
      title: (json['title'] as String?)?.trim() ?? '',
      url: json['url'] as String? ?? '',
      sourceName: source is Map<String, dynamic> ? (source['name'] as String? ?? 'Unknown') : 'Unknown',
      description: _nonEmpty(json['description']),
      content: _cleanContent(json['content']),
      imageUrl: _nonEmpty(json['image']),
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
    );
  }

  factory ArticleModel.fromEntity(Article a) => ArticleModel(
    title: a.title,
    url: a.url,
    sourceName: a.sourceName,
    description: a.description,
    content: a.content,
    imageUrl: a.imageUrl,
    publishedAt: a.publishedAt,
  );

  /// Row from the `saved_articles` table.
  factory ArticleModel.fromDbMap(Map<String, Object?> row) => ArticleModel(
    title: row['title']! as String,
    url: row['url']! as String,
    sourceName: row['source_name']! as String,
    description: row['description'] as String?,
    content: row['content'] as String?,
    imageUrl: row['image_url'] as String?,
    publishedAt: DateTime.tryParse(row['published_at'] as String? ?? ''),
  );

  Map<String, Object?> toDbMap({required DateTime savedAt}) => {
    'url': url,
    'title': title,
    'source_name': sourceName,
    'description': description,
    'content': content,
    'image_url': imageUrl,
    'published_at': publishedAt?.toUtc().toIso8601String(),
    'saved_at': savedAt.millisecondsSinceEpoch,
  };

  static String? _nonEmpty(Object? value) {
    if (value is! String) return null;
    final v = value.trim();
    return v.isEmpty ? null : v;
  }

  /// GNews truncates content and appends e.g. "... [1234 chars]".
  static String? _cleanContent(Object? value) {
    final v = _nonEmpty(value);
    return v?.replaceAll(RegExp(r'\s*\.{0,3}\s*\[\d+ chars\]$'), '…');
  }
}
