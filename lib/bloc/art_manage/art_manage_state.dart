import 'package:equatable/equatable.dart';

abstract class ArtManageState extends Equatable {
  const ArtManageState();
  @override
  List<Object> get props => [];
}

class ArtManageInitial extends ArtManageState {}

class ArtManageLoading extends ArtManageState {}

class ArtManageSuccess extends ArtManageState {
  final String message;
  const ArtManageSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class ArtManageError extends ArtManageState {
  final String error;
  const ArtManageError(this.error);
  @override
  List<Object> get props => [error];
}