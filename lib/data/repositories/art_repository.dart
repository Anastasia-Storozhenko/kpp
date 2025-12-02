// lib/data/repositories/art_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/art_item.dart';

class ArtRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ArtItem>> fetchAllItems() async {
    final photosSnap = await _firestore.collection('photos').get();
    final collectionsSnap = await _firestore.collection('collections').get();

    final List<ArtItem> items = [];

    // === ЗАВАНТАЖЕННЯ ОКРЕМИХ ФОТО ===
    for (var doc in photosSnap.docs) {
      final data = doc.data();
      items.add(ArtPhoto(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        tags: List<String>.from(data['tags'] ?? []),
        date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        imageUrl: data['imageUrl'] ?? '',
        authorId: data['authorId'] ?? 'unknown', // ВИПРАВЛЕНО!
      ));
    }

    // === ЗАВАНТАЖЕННЯ КОЛЕКЦІЙ ===
    for (var doc in collectionsSnap.docs) {
      final data = doc.data();

      // Вкладені фото в колекції
      final List<ArtPhoto> photosInCollection = [];
      if (data['photos'] != null) {
        for (var photoData in data['photos']) {
          photosInCollection.add(ArtPhoto(
            id: photoData['id'] ?? '',
            title: photoData['title'] ?? '',
            description: photoData['description'] ?? '',
            tags: List<String>.from(photoData['tags'] ?? []),
            date: (photoData['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
            imageUrl: photoData['imageUrl'] ?? '',
            authorId: photoData['authorId'] ?? data['authorId'] ?? 'unknown', // ВИПРАВЛЕНО!
          ));
        }
      }

      items.add(ArtCollection(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        tags: List<String>.from(data['tags'] ?? []),
        date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
        imageUrl: data['coverImageUrl'] ?? data['imageUrl'] ?? '',
        photos: photosInCollection,
        authorId: data['authorId'] ?? 'unknown', // ВИПРАВЛЕНО!
      ));
    }

    return items;
  }
}