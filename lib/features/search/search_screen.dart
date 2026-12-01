import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/cards.dart';
import '../../data/repositories.dart';

/// Search: debounced-ish live search over mock restaurants.
/// Uses [searchProvider] (family) so the query is the cache key.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchProvider(_query));
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Pizza, biryani, dosa…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: resultsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Search failed: $e')),
                data: (restaurants) {
                  if (restaurants.isEmpty) {
                    return const Center(
                      child: Text(
                        'No restaurants found.\nTry “pizza” or “biryani”.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: restaurants.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, i) =>
                        RestaurantCard(restaurant: restaurants[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
