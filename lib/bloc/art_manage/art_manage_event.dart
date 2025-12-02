import 'dart:typed_data';
import 'package:equatable/equatable.dart';

abstract class ArtManageEvent extends Equatable {
  const ArtManageEvent();
  @override
  List<Object?> get props => [];
}

// --- ВИДАЛЕННЯ ГОЛОВНОГО ЕЛЕМЕНТА ---
class DeleteArtItemEvent extends ArtManageEvent {
  final String id;
  final String imageUrl;
  final String collectionName; // 'photos' або 'collections'

  const DeleteArtItemEvent({required this.id, required this.imageUrl, required this.collectionName});
}

// --- ОНОВЛЕННЯ ГОЛОВНОГО ЕЛЕМЕНТА ---
class UpdateArtItemEvent extends ArtManageEvent {
  final String id;
  final String collectionName;
  final String currentImageUrl;

  final String newTitle;
  final String newDesc;
  final List<String> newTags;
  final DateTime newDate;
  final Uint8List? newImageBytes;

  const UpdateArtItemEvent({
    required this.id,
    required this.collectionName,
    required this.currentImageUrl,
    required this.newTitle,
    required this.newDesc,
    required this.newTags,
    required this.newDate,
    this.newImageBytes,
  });
}

// --- ВИДАЛЕННЯ ФОТО З СЕРЕДИНИ КОЛЕКЦІЇ ---
class DeleteInnerPhotoEvent extends ArtManageEvent {
  final String collectionId;
  final String innerPhotoId;
  final String innerPhotoUrl;

  const DeleteInnerPhotoEvent({
    required this.collectionId,
    required this.innerPhotoId,
    required this.innerPhotoUrl,
  });
}

// --- ОНОВЛЕННЯ ФОТО В СЕРЕДИНІ КОЛЕКЦІЇ ---
class UpdateInnerPhotoEvent extends ArtManageEvent {
  final String collectionId;
  final String innerPhotoId;
  final String currentImageUrl;

  final String newTitle;
  final String newDesc;
  final DateTime newDate;
  final Uint8List? newImageBytes;

  const UpdateInnerPhotoEvent({
    required this.collectionId,
    required this.innerPhotoId,
    required this.currentImageUrl,
    required this.newTitle,
    required this.newDesc,
    required this.newDate,
    this.newImageBytes,
  });

  @override
  List<Object?> get props => [collectionId, innerPhotoId, newTitle, newDesc, newDate, newImageBytes];
}