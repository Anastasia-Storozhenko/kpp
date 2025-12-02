import 'dart:typed_data'; // <--- Додано цей імпорт

abstract class CreateItemEvent {}

class CreatePhotoEvent extends CreateItemEvent {
  final String title;
  final String description;
  final List<String> tags;
  final DateTime date;
  final Uint8List imageBytes;

  CreatePhotoEvent(this.title, this.description, this.tags, this.date, this.imageBytes);
}

class CreateCollectionEvent extends CreateItemEvent {
  final String title;
  final String description;
  final List<String> tags;
  final DateTime date;
  final Uint8List coverImage;

  CreateCollectionEvent(this.title, this.description, this.tags, this.date, this.coverImage);
}

class UpdatePhotoEvent extends CreateItemEvent {
  final String id;
  final String title;
  final String description;
  final List<String> tags;
  final DateTime date;

  UpdatePhotoEvent(this.id, this.title, this.description, this.tags, this.date);
}

class UpdateCollectionEvent extends CreateItemEvent {
  final String id;
  final String title;
  final String description;
  final List<String> tags;
  final DateTime date;
  final Uint8List? coverImage;

  UpdateCollectionEvent(this.id, this.title, this.description, this.tags, this.date, {this.coverImage});
}