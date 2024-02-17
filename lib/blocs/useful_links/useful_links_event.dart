import 'package:equatable/equatable.dart';

abstract class UsefulLinksEvent extends Equatable {
  const UsefulLinksEvent();

  @override
  List<Object> get props => [];
}

class InitLinks extends UsefulLinksEvent {}

class UpdateLinks extends UsefulLinksEvent {}
