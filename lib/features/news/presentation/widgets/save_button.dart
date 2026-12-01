import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/article.dart';
import '../bloc/saved/saved_bloc.dart';

/// Bookmark icon that saves / unsaves [article]. Rebuilds only when
/// this article's saved status changes.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    final saved = context.select((SavedBloc b) => b.state.isSaved(article.url));
    return IconButton(
      tooltip: saved ? 'Remove from saved' : 'Save',
      isSelected: saved,
      icon: const Icon(Icons.bookmark_border),
      selectedIcon: const Icon(Icons.bookmark),
      onPressed: () => context.read<SavedBloc>().add(SavedToggled(article)),
    );
  }
}
