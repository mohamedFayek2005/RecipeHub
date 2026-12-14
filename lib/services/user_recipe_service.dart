import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_recipe.dart';

class UserRecipeService {
  UserRecipeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String userId) {
    return _firestore.collection('users').doc(userId).collection('recipes');
  }

  Stream<List<UserRecipe>> watchRecipes(String userId) {
    return _collection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) {
                final data = doc.data();
                return UserRecipe(
                  id: doc.id,
                  title: data['title'] as String? ?? 'Untitled recipe',
                  description: data['description'] as String? ?? '',
                );
              })
              .toList(growable: false),
        );
  }

  Future<void> createRecipe({
    required String userId,
    required String title,
    required String description,
  }) async {
    final recipe = _collection(userId).doc();
    await recipe.set({
      'ownerId': userId,
      'title': title.trim(),
      'description': description.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
