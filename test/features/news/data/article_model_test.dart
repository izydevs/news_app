import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/features/news/data/models/article_model.dart';

void main() {
  test('parses a GNews article and cleans truncated content', () {
    final model = ArticleModel.fromJson({
      'title': ' Sensex hits record ',
      'description': 'Markets rally',
      'content': 'Full text here ... [1234 chars]',
      'url': 'https://example.com/a',
      'image': '',
      'publishedAt': '2026-11-29T05:30:00Z',
      'source': {'name': 'Mint', 'url': 'https://livemint.com'},
    });

    expect(model.title, 'Sensex hits record');
    expect(model.sourceName, 'Mint');
    expect(model.content, 'Full text here…');
    expect(model.imageUrl, isNull);
    expect(model.publishedAt, DateTime.utc(2026, 11, 29, 5, 30));
  });

  test('tolerates missing fields', () {
    final model = ArticleModel.fromJson({'title': 'T', 'url': 'u'});
    expect(model.sourceName, 'Unknown');
    expect(model.publishedAt, isNull);
  });
}
