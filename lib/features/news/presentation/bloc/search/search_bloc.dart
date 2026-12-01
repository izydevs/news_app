import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/result.dart';
import '../../../domain/usecases/search_news.dart';
import '../articles_state.dart';

part 'search_event.dart';

class SearchBloc extends Bloc<SearchEvent, ArticlesState> {
  SearchBloc(this._searchNews) : super(const ArticlesInitial()) {
    // restartable: a new search or a clear cancels the one in flight,
    // so results for an older query never overwrite newer ones.
    on<SearchEvent>((event, emit) async {
      switch (event) {
        case SearchSubmitted():
          await _onSubmitted(event, emit);
        case SearchCleared():
          emit(const ArticlesInitial());
      }
    }, transformer: restartable());
  }

  final SearchNews _searchNews;

  Future<void> _onSubmitted(SearchSubmitted event, Emitter<ArticlesState> emit) async {
    final query = event.query.trim();
    if (query.isEmpty) return emit(const ArticlesInitial());

    emit(const ArticlesLoading());
    final result = await _searchNews(query);
    emit(switch (result) {
      Success(:final data) => ArticlesLoaded(data),
      Error(:final failure) => ArticlesFailure(failure.message),
    });
  }
}
