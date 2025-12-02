

import 'package:flutter/foundation.dart';

/// Абстрактний базовий клас для всіх елементів галереї
abstract class ArtItem {
  final String id;
  final String title;
  final String description;
  final List<String> tags;
  final DateTime date;
  final String imageUrl;
  final String authorId; // ← обов'язкове для безпеки Firestore!

  ArtItem({
    required this.id,
    required this.title,
    required this.description,
    required this.tags,
    required this.date,
    required this.imageUrl,
    required this.authorId,
  });

  // Додаємо зручний метод для пошуку (використовується в HomeScreen)
  bool matchesSearch(String query) {
    final lowerQuery = query.toLowerCase();
    return title.toLowerCase().contains(lowerQuery) ||
        tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
  }

  // Для debug
  @override
  String toString() => '$runtimeType(id: $id, title: $title, author: $authorId)';
}

/// Окреме фото
class ArtPhoto extends ArtItem {
  ArtPhoto({
    required String id,
    required String title,
    required String description,
    required List<String> tags,
    required DateTime date,
    required String imageUrl,
    required String authorId,
  }) : super(
    id: id,
    title: title,
    description: description,
    tags: tags,
    date: date,
    imageUrl: imageUrl,
    authorId: authorId,
  );
}

/// Колекція (альбом) фото
class ArtCollection extends ArtItem {
  final List<ArtPhoto> photos;

  ArtCollection({
    required String id,
    required String title,
    required String description,
    required List<String> tags,
    required DateTime date,
    required String imageUrl,
    required this.photos,
    required String authorId,
  }) : super(
    id: id,
    title: title,
    description: description,
    tags: tags,
    date: date,
    imageUrl: imageUrl,
    authorId: authorId,
  );


  bool get isNotEmpty => photos.isNotEmpty;
}