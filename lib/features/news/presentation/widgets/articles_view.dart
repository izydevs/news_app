import 'package:flutter/material.dart';

import '../../domain/entities/article.dart';
import '../bloc/articles_state.dart';
import '../pages/article_detail_page.dart';
import 'article_card.dart';

/// Renders any [ArticlesState]: spinner, error with retry, empty, or list.
class ArticlesView extends StatelessWidget {
  const ArticlesView({super.key, required this.state, required this.onRetry, this.onRefresh, this.initial});

  final ArticlesState state;
  final VoidCallback onRetry;
  final Future<void> Function()? onRefresh;
  final Widget? initial;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ArticlesInitial() => initial ?? const SizedBox.shrink(),
      ArticlesLoading() => const Center(child: CircularProgressIndicator()),
      ArticlesFailure(:final message) => _Message(
        icon: Icons.cloud_off_outlined,
        text: message,
        action: FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
      ),
      ArticlesLoaded(:final articles) when articles.isEmpty => const _Message(
        icon: Icons.article_outlined,
        text: 'No articles found.',
      ),
      ArticlesLoaded(:final articles) => _list(context, articles),
    };
  }

  Widget _list(BuildContext context, List<Article> articles) {
    final list = ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: articles.length,
      itemBuilder: (context, i) => ArticleCard(
        article: articles[i],
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => ArticleDetailPage(article: articles[i]))),
      ),
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
