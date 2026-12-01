import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/cards.dart';
import '../../data/mock_data.dart';
import '../../data/repositories.dart';
import '../search/search_screen.dart';

/// Home: greeting, search field, category chips, offers, restaurant list.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantsAsync = ref.watch(restaurantsProvider);
    final selectedCategory = ref.watch(_categoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Deliver to',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
            Text(
              'Koramangala, Bengaluru',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: restaurantsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (restaurants) {
          final filtered = selectedCategory == null
              ? restaurants
              : restaurants
                    .where((r) => r.cuisines.contains(selectedCategory))
                    .toList();
          final shown = filtered.isEmpty ? restaurants : filtered;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Craving something\n delicious?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                readOnly: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                decoration: const InputDecoration(
                  hintText: 'Search for restaurants, dishes…',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final cat = categories[i];
                    final selected = selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) => ref
                          .read(_categoryProvider.notifier)
                          .state = selected ? null : cat,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Top rated near you'),
              const SizedBox(height: 12),
              ...shown.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: RestaurantCard(restaurant: r),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mock data • No real orders are placed in this starter.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

final _categoryProvider = StateProvider<String?>((ref) => null);
