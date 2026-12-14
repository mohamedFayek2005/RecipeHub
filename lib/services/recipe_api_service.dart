import 'package:dio/dio.dart';

import '../models/meal.dart';

class RecipeApiService {
  RecipeApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://www.themealdb.com/api/json/v1/1',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
              sendTimeout: const Duration(seconds: 8),
            ),
          );

  final Dio _dio;

  Future<List<MealSummary>> searchMeals(String query) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/search.php',
        queryParameters: {'s': query.trim()},
      );
      final payload = response.data?['meals'];
      if (payload == null) return const [];
      if (payload is! List<dynamic>) {
        throw const RecipeApiException(
          'The recipe service returned data we could not read.',
        );
      }
      final meals = payload;
      return meals
          .whereType<Map<String, dynamic>>()
          .map(MealSummary.fromJson)
          .where((meal) => meal.id.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (error) {
      throw RecipeApiException(_messageFor(error));
    } on FormatException {
      throw const RecipeApiException(
        'The recipe service returned data we could not read.',
      );
    }
  }

  Future<MealDetails> getMealDetails(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/lookup.php',
        queryParameters: {'i': id},
      );
      final payload = response.data?['meals'];
      if (payload == null) {
        throw const RecipeApiException('This recipe is no longer available.');
      }
      if (payload is! List<dynamic> ||
          payload.isEmpty ||
          payload.first is! Map<String, dynamic>) {
        throw const RecipeApiException(
          'The recipe service returned data we could not read.',
        );
      }
      return MealDetails.fromJson(payload.first as Map<String, dynamic>);
    } on DioException catch (error) {
      throw RecipeApiException(_messageFor(error));
    }
  }

  String _messageFor(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The request took too long. Check your connection and try again.',
      DioExceptionType.connectionError =>
        'You appear to be offline. Reconnect and try again.',
      _ => 'We could not reach the recipe service. Please try again.',
    };
  }
}

class RecipeApiException implements Exception {
  const RecipeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
