import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/meal.dart';
import '../services/favorite_service.dart';

final favoriteServiceProvider = Provider<FavoriteService>(
  (ref) => FavoriteService(),
);

final favoriteMealsProvider = StreamProvider.family<List<MealSummary>, String>((
  ref,
  userId,
) {
  return ref.watch(favoriteServiceProvider).watchFavorites(userId);
});
