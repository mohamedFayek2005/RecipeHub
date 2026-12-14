import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_recipe.dart';
import '../services/user_recipe_service.dart';

final userRecipeServiceProvider = Provider<UserRecipeService>(
  (ref) => UserRecipeService(),
);

final userRecipesProvider = StreamProvider.family<List<UserRecipe>, String>((
  ref,
  userId,
) {
  return ref.watch(userRecipeServiceProvider).watchRecipes(userId);
});
