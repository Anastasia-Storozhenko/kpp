import 'package:equatable/equatable.dart';
abstract class ArtGalleryEvent extends Equatable {
  const ArtGalleryEvent();
  @override
  List<Object?> get props => [];
}
class LoadArtItemsEvent extends ArtGalleryEvent {}
class RefreshArtItemsEvent extends ArtGalleryEvent {}  