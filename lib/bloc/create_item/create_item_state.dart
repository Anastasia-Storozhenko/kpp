abstract class CreateItemState {}

class CreateItemInitial extends CreateItemState {}

class CreateItemLoading extends CreateItemState {}

class CreateItemSuccess extends CreateItemState {
  final String? collectionId;
  final String? itemId;

  CreateItemSuccess({this.collectionId, this.itemId});
}

class CreateItemError extends CreateItemState {
  final String message;
  CreateItemError(this.message);
}