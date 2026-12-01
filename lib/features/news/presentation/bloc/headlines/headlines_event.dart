part of 'headlines_bloc.dart';

sealed class HeadlinesEvent extends Equatable {
  const HeadlinesEvent();
  @override
  List<Object?> get props => [];
}

/// First load, or Retry after an error. Shows the spinner.
final class HeadlinesRequested extends HeadlinesEvent {
  const HeadlinesRequested();
}

/// Pull-to-refresh. Keeps the current list on screen; [completer]
/// finishes when the request is done so the RefreshIndicator can hide.
final class HeadlinesRefreshed extends HeadlinesEvent {
  HeadlinesRefreshed() : completer = Completer<void>();
  final Completer<void> completer;
}
