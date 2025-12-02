// lib/bloc/art_gallery/art_gallery_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/art_repository.dart';
import '../../models/art_item.dart';
import 'art_gallery_event.dart';
import 'art_gallery_state.dart';

class ArtGalleryBloc extends Bloc<ArtGalleryEvent, ArtGalleryState> {
  final ArtRepository _repository = ArtRepository();

  ArtGalleryBloc() : super(ArtGalleryInitialState()) {
    on<LoadArtItemsEvent>(_onLoad);
    on<RefreshArtItemsEvent>(_onRefresh);
  }

  Future<void> _onLoad(
      LoadArtItemsEvent event,
      Emitter<ArtGalleryState> emit,
      ) async {
    emit(const ArtGalleryLoadingState());
    try {
      final items = await _repository.fetchAllItems();
      emit(ArtGalleryLoadedState(items));
    } catch (e) {
      emit(const ArtGalleryErrorState('Не вдалося завантажити дані з Firestore'));
    }
  }

  Future<void> _onRefresh(
      RefreshArtItemsEvent event,
      Emitter<ArtGalleryState> emit,
      ) async {
    final oldItems = state is ArtGalleryLoadedState
        ? (state as ArtGalleryLoadedState).items
        : <ArtItem>[];

    emit(ArtGalleryLoadingState(oldItems: oldItems));

    try {
      final items = await _repository.fetchAllItems();
      emit(ArtGalleryLoadedState(items));
    } catch (e) {
      emit(ArtGalleryErrorState(
        'Не вдалося оновити дані',
        oldItems: oldItems,
      ));
    }
  }
}