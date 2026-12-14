class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Untitled recipe',
      thumbnailUrl: json['strMealThumb']?.toString() ?? '',
      category: _optionalString(json['strCategory']),
      area: _optionalString(json['strArea']),
    );
  }
}

class MealDetails extends MealSummary {
  const MealDetails({
    required super.id,
    required super.name,
    required super.thumbnailUrl,
    super.category,
    super.area,
    required this.instructions,
    required this.ingredients,
  });

  final String instructions;
  final List<MealIngredient> ingredients;

  factory MealDetails.fromJson(Map<String, dynamic> json) {
    final ingredients = <MealIngredient>[];
    for (var index = 1; index <= 20; index++) {
      final name = json['strIngredient$index']?.toString().trim() ?? '';
      if (name.isEmpty) continue;
      final measure = json['strMeasure$index']?.toString().trim() ?? '';
      ingredients.add(MealIngredient(name: name, measure: measure));
    }

    return MealDetails(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Untitled recipe',
      thumbnailUrl: json['strMealThumb']?.toString() ?? '',
      category: _optionalString(json['strCategory']),
      area: _optionalString(json['strArea']),
      instructions: json['strInstructions']?.toString().trim() ?? '',
      ingredients: List.unmodifiable(ingredients),
    );
  }
}

class MealIngredient {
  const MealIngredient({required this.name, required this.measure});

  final String name;
  final String measure;
}

String? _optionalString(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
