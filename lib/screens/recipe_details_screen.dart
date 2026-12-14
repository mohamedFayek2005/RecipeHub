import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal.dart';
import '../providers/auth_providers.dart';
import '../providers/favorite_providers.dart';
import '../providers/recipe_providers.dart';

class RecipeDetailsScreen extends ConsumerWidget {
  const RecipeDetailsScreen({required this.mealId, super.key});

  final String mealId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(recipeDetailsProvider(mealId));
    final user = ref.watch(authStateProvider).asData?.value;
    final favorites = user == null
        ? null
        : ref.watch(favoriteMealsProvider(user.uid));
    final isFavorite =
        favorites?.asData?.value.any((meal) => meal.id == mealId) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe details'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
            onPressed: user == null
                ? null
                : () async {
                    final meal = details.asData?.value;
                    if (meal == null) return;
                    try {
                      await ref
                          .read(favoriteServiceProvider)
                          .toggleFavorite(user.uid, meal);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not update favorites. Try again.',
                            ),
                          ),
                        );
                      }
                    }
                  },
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? const Color(0xFFB64049) : null,
            ),
          ),
        ],
      ),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 44),
                const SizedBox(height: 12),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: () =>
                      ref.invalidate(recipeDetailsProvider(mealId)),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (meal) => _DetailsContent(meal: meal),
      ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.meal});

  final MealDetails meal;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 1.25,
                child: Image.network(
                  meal.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFFE6EEE7),
                    child: Center(
                      child: Icon(Icons.restaurant_rounded, size: 54),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
          sliver: SliverList.list(
            children: [
              Text(
                meal.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF18382D),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                [meal.category, meal.area].whereType<String>().join('  •  '),
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: const Color(0xFF68756E)),
              ),
              const SizedBox(height: 26),
              Text(
                'Ingredients',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (meal.ingredients.isEmpty)
                const Text(
                  'Ingredient details are not available for this recipe.',
                )
              else
                ...meal.ingredients.map((item) => _IngredientRow(item: item)),
              const SizedBox(height: 24),
              Text(
                'Instructions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Text(
                meal.instructions.isEmpty
                    ? 'Instructions are not available for this recipe.'
                    : meal.instructions,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(height: 1.55),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.item});

  final MealIngredient item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 19,
            color: Color(0xFF43815F),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(item.name)),
          if (item.measure.isNotEmpty)
            Text(
              item.measure,
              style: const TextStyle(color: Color(0xFF68756E)),
            ),
        ],
      ),
    );
  }
}
