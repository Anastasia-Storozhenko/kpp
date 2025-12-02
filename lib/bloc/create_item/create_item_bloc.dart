import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../models/art_item.dart';
import 'create_item_event.dart';
import 'create_item_state.dart';
import '../../services/user_interaction_service.dart';

class CreateItemBloc extends Bloc<CreateItemEvent, CreateItemState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;
  final UserInteractionService _interactionService = UserInteractionService();

  CreateItemBloc() : super(CreateItemInitial()) {
    on<CreatePhotoEvent>(_onCreatePhoto);
    on<CreateCollectionEvent>(_onCreateCollection);
    on<UpdatePhotoEvent>(_onUpdatePhoto);
    on<UpdateCollectionEvent>(_onUpdateCollection);
  }

  Future<void> _onCreatePhoto(CreatePhotoEvent event, Emitter<CreateItemState> emit) async {

    emit(CreateItemLoading());

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw "Не авторизовано";

      // 1. Завантаження картинки в Supabase
      final fileName = '${const Uuid().v4()}.jpg';
      await _supabase.storage.from('art-photos').uploadBinary(fileName, event.imageBytes);
      final imageUrl = _supabase.storage.from('art-photos').getPublicUrl(fileName);


      // 2. Збереження фото в Firestore
      final docRef = await _firestore.collection('photos').add({
        'title': event.title,
        'description': event.description,
        'tags': event.tags,
        'date': Timestamp.fromDate(event.date),
        'imageUrl': imageUrl,
        'authorId': userId,

      });


      await _interactionService.notifySubscribers(
        newPostTitle: event.title,
        newPostId: docRef.id,
        postType: 'photo',
      );



      emit(CreateItemSuccess());
    } catch (e) {

      emit(CreateItemError(e.toString()));
    }
  }
  Future<void> _onCreateCollection(CreateCollectionEvent event, Emitter<CreateItemState> emit) async {

    emit(CreateItemLoading());
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw "Не авторизовано";

      // Завантаження обкладинки
      final fileName = '${const Uuid().v4()}.jpg';
      await _supabase.storage.from('art-photos').uploadBinary(fileName, event.coverImage);
      final coverUrl = _supabase.storage.from('art-photos').getPublicUrl(fileName);


      // Збереження колекції
      final docRef = await _firestore.collection('collections').add({
        'title': event.title,
        'description': event.description,
        'tags': event.tags,
        'date': Timestamp.fromDate(event.date),
        'coverImageUrl': coverUrl,
        'authorId': userId,
        'photos': <Map<String, dynamic>>[],
        'createdAt': FieldValue.serverTimestamp(),
      });



      await _interactionService.notifySubscribers(
        newPostTitle: event.title,
        newPostId: docRef.id,
        postType: 'collection',
      );


      emit(CreateItemSuccess(collectionId: docRef.id)); // Повертаємо ID колекції
    } catch (e) {

      emit(CreateItemError(e.toString()));
    }
  }



  Future<void> _onUpdatePhoto(UpdatePhotoEvent event, Emitter<CreateItemState> emit) async {
    emit(CreateItemLoading());
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw "Не авторизовано";

      await _firestore.collection('photos').doc(event.id).update({
        'title': event.title,
        'description': event.description,
        'tags': event.tags,
        'date': Timestamp.fromDate(event.date),
      });

      emit(CreateItemSuccess());
    } catch (e) {
      emit(CreateItemError(e.toString()));
    }
  }

  Future<void> _onUpdateCollection(UpdateCollectionEvent event, Emitter<CreateItemState> emit) async {

    emit(CreateItemLoading());
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) throw "Не авторизовано";

      Map<String, dynamic> updateData = {
        'title': event.title,
        'description': event.description,
        'tags': event.tags,
        'date': Timestamp.fromDate(event.date),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Якщо нова обкладинка завантажена
      if (event.coverImage != null) {
        final fileName = '${const Uuid().v4()}.jpg';
        await _supabase.storage.from('art-photos').uploadBinary(fileName, event.coverImage!);
        final coverUrl = _supabase.storage.from('art-photos').getPublicUrl(fileName);
        updateData['coverImageUrl'] = coverUrl;

      }

      await _firestore.collection('collections').doc(event.id).update(updateData);




      emit(CreateItemSuccess(itemId: event.id));
    } catch (e) {

      emit(CreateItemError(e.toString()));
    }
  }
}