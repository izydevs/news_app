part of 'saved_bloc.dart';

sealed class SavedEvent extends Equatable {
  const SavedEvent();
  @override
  List<Object?> get props => [];
}

/// Start listening to the database. Sent once when the app starts.
final class SavedSubscriptionRequested extends SavedEvent {
  const SavedSubscriptionRequested();
}

/// Save the article if it isn't saved, otherwise remove it.
final class SavedToggled extends SavedEvent {
  const SavedToggled(this.article);
  final Article article;
  @override
  List<Object?> get props => [article];
}
