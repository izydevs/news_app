import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/result.dart';
import '../../../domain/entities/article.dart';
import '../../../domain/usecases/remove_saved_article.dart';
import '../../../domain/usecases/save_article.dart';
import '../../../domain/usecases/watch_saved_articles.dart';

part 'saved_event.dart';
part 'saved_state.dart';

/// App-wide: one instance above MaterialApp, so every bookmark icon
/// and the Saved page read the same list.
class SavedBloc extends Bloc<SavedEvent, SavedState> {
  SavedBloc(this._watchSaved, this._save, this._remove) : super(const SavedState()) {
    on<SavedSubscriptionRequested>(_onSubscriptionRequested, transformer: restartable());
    // sequential: rapid taps on the same icon are applied in order.
    on<SavedToggled>(_onToggled, transformer: sequential());
  }

  final WatchSavedArticles _watchSaved;
  final SaveArticle _save;
  final RemoveSavedArticle _remove;

  Future<void> _onSubscriptionRequested(SavedSubscriptionRequested event, Emitter<SavedState> emit) {
    return emit.forEach<Result<List<Article>>>(
      _watchSaved(),
      onData: (result) => switch (result) {
        Success(:final data) => state.copyWith(status: SavedStatus.ready, articles: data),
        Error(:final failure) => state.copyWith(status: SavedStatus.failure, errorMessage: failure.message),
      },
    );
  }

  Future<void> _onToggled(SavedToggled event, Emitter<SavedState> emit) async {
    final article = event.article;
    final result = state.isSaved(article.url) ? await _remove(article.url) : await _save(article);
    // On success the database stream emits the new list; only failures need handling here.
    if (result case Error(:final failure)) {
      emit(state.copyWith(errorMessage: failure.message));
    }
  }
}
