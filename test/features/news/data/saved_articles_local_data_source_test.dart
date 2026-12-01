import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/core/database/app_database.dart';
import 'package:news_app/features/news/data/datasources/saved_articles_local_data_source.dart';
import 'package:news_app/features/news/data/models/article_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SqfliteSavedArticlesDataSource source;
  var now = DateTime(2026, 11, 29, 9);

  final a = ArticleModel(
    title: 'A',
    url: 'https://a',
    sourceName: 'Mint',
    description: 'desc',
    imageUrl: 'https://img',
    publishedAt: DateTime.utc(2026, 11, 29, 5, 30),
  );
  const b = ArticleModel(title: 'B', url: 'https://b', sourceName: 'ET');

  setUp(() async {
    db = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    source = SqfliteSavedArticlesDataSource(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('save and read back every field', () async {
    await source.save(a);
    final all = await source.watchAll().first;
    expect(all, [a]);
    expect(await source.isSaved(a.url), isTrue);
  });

  test('newest saved first, and saving twice does not duplicate', () async {
    await source.save(a);
    now = now.add(const Duration(minutes: 1));
    await source.save(b);
    await source.save(b);
    expect((await source.watchAll().first).map((e) => e.url), ['https://b', 'https://a']);
  });

  test('watchAll emits again after save and remove', () async {
    final emissions = source.watchAll().map((l) => l.map((e) => e.title).toList());
    final expectation = expectLater(
      emissions,
      emitsInOrder([
        <String>[],
        ['A'],
        <String>[],
      ]),
    );
    await Future<void>.delayed(Duration.zero);
    await source.save(a);
    await Future<void>.delayed(Duration.zero);
    await source.remove(a.url);
    await expectation;
  });
}
