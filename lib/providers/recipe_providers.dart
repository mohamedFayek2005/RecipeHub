import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal.dart';
import '../services/recipe_api_service.dart';

final recipeApiProvider = Provider<RecipeApiService>((ref) {
  return RecipeApiService();
});

final recipeSearchProvider = FutureProvider.family<List<MealSummary>, String>((
  ref,
  query,
) {
  return ref.watch(recipeApiProvider).searchMeals(query);
});

final recipeDetailsProvider = FutureProvider.family<MealDetails, String>((
  ref,
  id,
) {
  return ref.watch(recipeApiProvider).getMealDetails(id);
});
