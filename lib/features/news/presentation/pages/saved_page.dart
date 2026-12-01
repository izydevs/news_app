import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/article.dart';
import '../bloc/saved/saved_bloc.dart';
import '../widgets/article_card.dart';
import 'article_detail_page.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: BlocBuilder<SavedBloc, SavedState>(
        builder: (context, state) {
          if (state.status == SavedStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.articles.isEmpty) {
            return _Empty(failed: state.status == SavedStatus.failure);
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: state.articles.length,
            itemBuilder: (context, i) {
              final article = state.articles[i];
              return Dismissible(
                key: ValueKey(article.url),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 32),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onErrorContainer),
                ),
                onDismissed: (_) => _remove(context, article),
                child: ArticleCard(
                  article: article,
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => ArticleDetailPage(article: article))),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _remove(BuildContext context, Article article) {
    final bloc = context.read<SavedBloc>()..add(SavedToggled(article));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from saved'),
          action: SnackBarAction(label: 'Undo', onPressed: () => bloc.add(SavedToggled(article))),
        ),
      );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.failed});
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              failed
                  ? 'Could not load saved articles.'
                  : 'No saved articles yet.\nTap the bookmark on any story to keep it here.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
