import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart';
import '../bloc/articles_state.dart';
import '../bloc/search/search_bloc.dart';
import '../widgets/articles_view.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<SearchBloc>(), child: const _SearchView());
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();
  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Search only on submit: the free tier has ~100 requests a day.
  void _submit() => context.read<SearchBloc>().add(SearchSubmitted(_controller.text));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'Search news',
            border: InputBorder.none,
            suffixIcon: IconButton(
              tooltip: 'Clear',
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                context.read<SearchBloc>().add(const SearchCleared());
              },
            ),
          ),
        ),
      ),
      body: BlocBuilder<SearchBloc, ArticlesState>(
        builder: (context, state) => ArticlesView(
          state: state,
          onRetry: _submit,
          initial: const Center(child: Text('Type a topic and press search.')),
        ),
      ),
    );
  }
}
