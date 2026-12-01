import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../models/article_model.dart';

abstract interface class SavedArticlesLocalDataSource {
  /// Emits the saved list now and again after every change, newest first.
  Stream<List<ArticleModel>> watchAll();
  Future<bool> isSaved(String url);
  Future<void> save(ArticleModel article);
  Future<void> remove(String url);
}

class SqfliteSavedArticlesDataSource implements SavedArticlesLocalDataSource {
  SqfliteSavedArticlesDataSource(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;
  final _changes = StreamController<void>.broadcast();

  static const _table = AppDatabase.savedArticlesTable;

  @override
  Stream<List<ArticleModel>> watchAll() async* {
    yield await _getAll();
    await for (final _ in _changes.stream) {
      yield await _getAll();
    }
  }

  @override
  Future<bool> isSaved(String url) => _guard(() async {
    final rows = await _db.query(_table, columns: ['url'], where: 'url = ?', whereArgs: [url], limit: 1);
    return rows.isNotEmpty;
  });

  @override
  Future<void> save(ArticleModel article) => _guard(() async {
    await _db.insert(
      _table,
      article.toDbMap(savedAt: _clock()),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changes.add(null);
  });

  @override
  Future<void> remove(String url) => _guard(() async {
    await _db.delete(_table, where: 'url = ?', whereArgs: [url]);
    _changes.add(null);
  });

  Future<List<ArticleModel>> _getAll() => _guard(() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(ArticleModel.fromDbMap).toList();
  });

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DatabaseException catch (e) {
      throw CacheException(e.toString());
    }
  }
}
