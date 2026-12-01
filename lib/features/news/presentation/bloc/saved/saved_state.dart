part of 'saved_bloc.dart';

enum SavedStatus { loading, ready, failure }

final class SavedState extends Equatable {
  const SavedState({this.status = SavedStatus.loading, this.articles = const [], this.errorMessage});

  final SavedStatus status;
  final List<Article> articles;

  /// Set when the last action failed; the UI shows it once in a snackbar.
  final String? errorMessage;

  bool isSaved(String url) => articles.any((a) => a.url == url);

  SavedState copyWith({SavedStatus? status, List<Article>? articles, String? errorMessage}) => SavedState(
    status: status ?? this.status,
    articles: articles ?? this.articles,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, articles, errorMessage];
}
