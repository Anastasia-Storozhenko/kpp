import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'art_manage_event.dart';
import 'art_manage_state.dart';

class ArtManageBloc extends Bloc<ArtManageEvent, ArtManageState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  ArtManageBloc() : super(ArtManageInitial()) {
    on<DeleteArtItemEvent>(_onDelete);
    on<UpdateArtItemEvent>(_onUpdate);
    on<DeleteInnerPhotoEvent>(_onDeleteInnerPhoto);
    on<UpdateInnerPhotoEvent>(_onUpdateInnerPhoto);
  }

  // 1. ВИДАЛЕННЯ (Фото або Колекції)
  Future<void> _onDelete(DeleteArtItemEvent event, Emitter<ArtManageState> emit) async {
    emit(ArtManageLoading());
    try {
      // Видаляємо документ з Firestore
      await _firestore.collection(event.collectionName).doc(event.id).delete();

      // Видаляємо картинку з Supabase
      try {
        final fileName = event.imageUrl.split('/').last;
        await _supabase.storage.from('art-photos').remove([fileName]);
      } catch (e) {
        print("Warning: Could not delete image from Supabase: $e");
      }

      emit(const ArtManageSuccess("Item deleted successfully!"));
    } catch (e) {
      emit(ArtManageError("Failed to delete: $e"));
    }
  }

  // 2. ОНОВЛЕННЯ (Фото або Колекції)
  Future<void> _onUpdate(UpdateArtItemEvent event, Emitter<ArtManageState> emit) async {
    emit(ArtManageLoading());
    try {
      String finalImageUrl = event.currentImageUrl;

      // Якщо користувач вибрав нову картинку
      if (event.newImageBytes != null) {
        // Пробуємо видалити стару
        try {
          final oldFileName = event.currentImageUrl.split('/').last;
          await _supabase.storage.from('art-photos').remove([oldFileName]);
        } catch (_) {}

        // Завантажуємо нову
        final newFileName = '${const Uuid().v4()}.jpg';
        await _supabase.storage.from('art-photos').uploadBinary(newFileName, event.newImageBytes!);
        finalImageUrl = 'https://dtqtsknfoqsscviizfyn.supabase.co/storage/v1/object/public/art-photos/$newFileName';
      }

      // Оновлюємо поля у Firestore
      await _firestore.collection(event.collectionName).doc(event.id).update({
        'title': event.newTitle,
        'description': event.newDesc,
        'tags': event.newTags,
        'date': Timestamp.fromDate(event.newDate),
        if (event.collectionName == 'collections') 'coverImageUrl': finalImageUrl
        else 'imageUrl': finalImageUrl,
      });

      emit(const ArtManageSuccess("Item updated successfully!"));
    } catch (e) {
      emit(ArtManageError("Failed to update: $e"));
    }
  }

  // 3. ВИДАЛЕННЯ ФОТО З МАСИВУ КОЛЕКЦІЇ
  Future<void> _onDeleteInnerPhoto(DeleteInnerPhotoEvent event, Emitter<ArtManageState> emit) async {
    emit(ArtManageLoading());
    try {
      final docRef = _firestore.collection('collections').doc(event.collectionId);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        List<dynamic> photos = List.from(data['photos'] ?? []);

        // Видаляємо об'єкт з масиву
        photos.removeWhere((photo) => photo['id'] == event.innerPhotoId);

        // Оновлюємо масив у Firestore
        await docRef.update({'photos': photos});

        // Видаляємо файл
        try {
          final fileName = event.innerPhotoUrl.split('/').last;
          await _supabase.storage.from('art-photos').remove([fileName]);
        } catch (_) {}
      }
      emit(const ArtManageSuccess("Photo removed from collection!"));
    } catch (e) {
      emit(ArtManageError("Error deleting inner photo: $e"));
    }
  }

  // 4. ОНОВЛЕННЯ ФОТО В МАСИВІ КОЛЕКЦІЇ
  Future<void> _onUpdateInnerPhoto(UpdateInnerPhotoEvent event, Emitter<ArtManageState> emit) async {
    emit(ArtManageLoading());
    try {
      final docRef = _firestore.collection('collections').doc(event.collectionId);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        List<dynamic> photos = List.from(data['photos'] ?? []);

        // 1. Якщо завантажили нову картинку — міняємо в Supabase
        String finalUrl = event.currentImageUrl;

        if (event.newImageBytes != null) {
          // Видаляємо стару
          try {
            final oldFileName = event.currentImageUrl.split('/').last;
            await _supabase.storage.from('art-photos').remove([oldFileName]);
          } catch (_) {}

          // Заливаємо нову
          final newFileName = '${const Uuid().v4()}.jpg';
          await _supabase.storage.from('art-photos').uploadBinary(newFileName, event.newImageBytes!);
          finalUrl = 'https://dtqtsknfoqsscviizfyn.supabase.co/storage/v1/object/public/art-photos/$newFileName';
        }

        // 2. Знаходимо потрібне фото в масиві і оновлюємо ВСІ поля
        for (var i = 0; i < photos.length; i++) {
          if (photos[i]['id'] == event.innerPhotoId) {
            photos[i]['title'] = event.newTitle;
            photos[i]['description'] = event.newDesc;
            photos[i]['imageUrl'] = finalUrl; // Оновлюємо посилання
            photos[i]['date'] = Timestamp.fromDate(event.newDate); // Оновлюємо дату
            break;
          }
        }

        // 3. Зберігаємо оновлений масив у Firestore
        await docRef.update({'photos': photos});
      }
      emit(const ArtManageSuccess("Inner photo updated successfully!"));
    } catch (e) {
      emit(ArtManageError("Error updating inner photo: $e"));
    }
  }
}