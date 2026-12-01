import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/article.dart';
import '../widgets/article_card.dart';
import '../widgets/save_button.dart';

class ArticleDetailPage extends StatelessWidget {
  const ArticleDetailPage({super.key, required this.article});
  final Article article;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(Uri.parse(article.url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not open the article.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = article.content ?? article.description;
    return Scaffold(
      appBar: AppBar(
        title: Text(article.sourceName),
        actions: [SaveButton(article: article)],
      ),
      body: ListView(
        children: [
          if (article.imageUrl != null)
            Hero(
              tag: article.url,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(imageUrl: article.imageUrl!, fit: BoxFit.cover),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(article.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                SourceLine(article: article),
                if (body != null) ...[
                  const SizedBox(height: 16),
                  Text(body, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _open(context),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Read full article'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
