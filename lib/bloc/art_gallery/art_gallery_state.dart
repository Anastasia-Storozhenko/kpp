import 'package:equatable/equatable.dart';
import '../../models/art_item.dart';
abstract class ArtGalleryState extends Equatable {
  const ArtGalleryState();
  @override
  List<Object?> get props => [];
}
class ArtGalleryInitialState extends ArtGalleryState {}
class ArtGalleryLoadingState extends ArtGalleryState {
  final List<ArtItem> oldItems;
  const ArtGalleryLoadingState({this.oldItems = const []});
  @override
  List<Object?> get props => [oldItems];
}
class ArtGalleryLoadedState extends ArtGalleryState {
  final List<ArtItem> items;
  const ArtGalleryLoadedState(this.items);
  @override
  List<Object?> get props => [items];
}
class ArtGalleryErrorState extends ArtGalleryState {
  final String message;
  final List<ArtItem> oldItems;
  const ArtGalleryErrorState(this.message, {this.oldItems = const []});
  @override
  List<Object?> get props => [message, oldItems];
}
