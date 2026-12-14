import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String userId) {
    return _firestore.collection('users').doc(userId).collection('favorites');
  }

  Stream<List<MealSummary>> watchFavorites(String userId) {
    return _collection(userId)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) {
                final data = doc.data();
                return MealSummary(
                  id: doc.id,
                  name: data['name'] as String? ?? 'Untitled recipe',
                  thumbnailUrl: data['thumbnailUrl'] as String? ?? '',
                  category: data['category'] as String?,
                  area: data['area'] as String?,
                );
              })
              .toList(growable: false),
        );
  }

  Future<void> toggleFavorite(String userId, MealSummary meal) async {
    final reference = _collection(userId).doc(meal.id);
    final existing = await reference.get();
    if (existing.exists) {
      await reference.delete();
      return;
    }

    await reference.set({
      'name': meal.name,
      'thumbnailUrl': meal.thumbnailUrl,
      'category': meal.category,
      'area': meal.area,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }
}
