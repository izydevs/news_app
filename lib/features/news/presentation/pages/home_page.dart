import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart';
import '../../../theme/presentation/widgets/theme_menu_button.dart';
import '../../domain/entities/news_category.dart';
import '../bloc/articles_state.dart';
import '../bloc/headlines/headlines_bloc.dart';
import '../widgets/articles_view.dart';
import 'saved_page.dart';
import 'search_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: NewsCategory.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Headlines'),
          actions: [
            const ThemeMenuButton(),
            IconButton(
              tooltip: 'Saved',
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SavedPage())),
            ),
            IconButton(
              tooltip: 'Search',
              icon: const Icon(Icons.search),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchPage())),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final c in NewsCategory.values) Tab(text: c.label)],
          ),
        ),
        body: TabBarView(children: [for (final c in NewsCategory.values) _CategoryTab(category: c)]),
      ),
    );
  }
}

/// Each tab owns its bloc and stays alive, so switching tabs
/// doesn't spend another API request.
class _CategoryTab extends StatefulWidget {
  const _CategoryTab({required this.category});
  final NewsCategory category;

  @override
  State<_CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<_CategoryTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider(
      create: (_) => sl<HeadlinesBloc>(param1: widget.category)..add(const HeadlinesRequested()),
      child: BlocBuilder<HeadlinesBloc, ArticlesState>(
        builder: (context, state) {
          final bloc = context.read<HeadlinesBloc>();
          return ArticlesView(
            state: state,
            onRetry: () => bloc.add(const HeadlinesRequested()),
            onRefresh: () {
              final event = HeadlinesRefreshed();
              bloc.add(event);
              return event.completer.future;
            },
          );
        },
      ),
    );
  }
}
