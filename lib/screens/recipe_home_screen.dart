import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal.dart';
import '../providers/recipe_providers.dart';
import 'add_recipe_screen.dart';
import 'recipe_details_screen.dart';

class RecipeHomeScreen extends ConsumerStatefulWidget {
  const RecipeHomeScreen({super.key});

  @override
  ConsumerState<RecipeHomeScreen> createState() => _RecipeHomeScreenState();
}

class _RecipeHomeScreenState extends ConsumerState<RecipeHomeScreen> {
  final _searchController = TextEditingController();
  String _query = 'chicken';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _query = query);
  }

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipeSearchProvider(_query));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddRecipeScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Share a recipe'),
      ),
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.restaurant_menu_rounded, color: Color(0xFF245B45)),
            SizedBox(width: 9),
            Text('RecipeHub', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good food starts here',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF18382D),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Discover something delicious to make today.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: const Color(0xFF68756E)),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                          decoration: const InputDecoration(
                            hintText: 'Search recipes or ingredients',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: _search,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _query == 'chicken'
                          ? 'Popular recipes'
                          : 'Search results',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF18382D),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    'Live results',
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: const Color(0xFF6E7C72)),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.public_rounded,
                    size: 15,
                    color: Color(0xFF43815F),
                  ),
                ],
              ),
            ),
            Expanded(
              child: recipes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _MessageState(
                  icon: Icons.cloud_off_outlined,
                  title: 'Recipes are unavailable',
                  message: error.toString(),
                  actionLabel: 'Try again',
                  onAction: () => ref.invalidate(recipeSearchProvider(_query)),
                ),
                data: (items) => items.isEmpty
                    ? _MessageState(
                        icon: Icons.search_off_rounded,
                        title: 'No recipes found',
                        message: 'Try another recipe name or ingredient.',
                        actionLabel: 'Search again',
                        onAction: () => _searchController.clear(),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(recipeSearchProvider(_query));
                          try {
                            await ref.read(recipeSearchProvider(_query).future);
                          } catch (_) {
                            // The provider's error state presents the retry UI.
                          }
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) => _RecipeCard(
                            meal: items[index],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecipeDetailsScreen(
                                  mealId: items[index].id,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.meal, required this.onTap});

  final MealSummary meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.72,
              child: Image.network(
                meal.thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFE6EEE7),
                  child: Center(
                    child: Icon(
                      Icons.restaurant_rounded,
                      size: 42,
                      color: Color(0xFF245B45),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 14, 15),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(0xFF18382D),
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          [
                            meal.category,
                            meal.area,
                          ].whereType<String>().join('  •  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: const Color(0xFF758078)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    color: Color(0xFF43815F),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: const Color(0xFF789185)),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 7),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
