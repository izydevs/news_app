import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/result.dart';
import '../../../domain/entities/news_category.dart';
import '../../../domain/usecases/get_top_headlines.dart';
import '../articles_state.dart';

part 'headlines_event.dart';

class HeadlinesBloc extends Bloc<HeadlinesEvent, ArticlesState> {
  HeadlinesBloc(this._getTopHeadlines, this.category) : super(const ArticlesInitial()) {
    // droppable: ignore taps on Retry / pulls while a request is already running.
    on<HeadlinesRequested>(_onRequested, transformer: droppable());
    on<HeadlinesRefreshed>(_onRefreshed, transformer: droppable());
  }

  final GetTopHeadlines _getTopHeadlines;
  final NewsCategory category;

  Future<void> _onRequested(HeadlinesRequested event, Emitter<ArticlesState> emit) async {
    emit(const ArticlesLoading());
    await _fetch(emit);
  }

  Future<void> _onRefreshed(HeadlinesRefreshed event, Emitter<ArticlesState> emit) async {
    try {
      if (state is! ArticlesLoaded) emit(const ArticlesLoading());
      await _fetch(emit);
    } finally {
      event.completer.complete();
    }
  }

  Future<void> _fetch(Emitter<ArticlesState> emit) async {
    final result = await _getTopHeadlines(category);
    emit(switch (result) {
      Success(:final data) => ArticlesLoaded(data),
      Error(:final failure) => ArticlesFailure(failure.message),
    });
  }
}
