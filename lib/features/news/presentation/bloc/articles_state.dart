import 'package:equatable/equatable.dart';

import '../../domain/entities/article.dart';

/// Shared by the headlines and search blocs.
sealed class ArticlesState extends Equatable {
  const ArticlesState();
  @override
  List<Object?> get props => [];
}

final class ArticlesInitial extends ArticlesState {
  const ArticlesInitial();
}

final class ArticlesLoading extends ArticlesState {
  const ArticlesLoading();
}

final class ArticlesLoaded extends ArticlesState {
  const ArticlesLoaded(this.articles);
  final List<Article> articles;
  @override
  List<Object?> get props => [articles];
}

final class ArticlesFailure extends ArticlesState {
  const ArticlesFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
