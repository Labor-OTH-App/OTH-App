import 'package:equatable/equatable.dart';
import 'package:oth_app/models/useful_links/useful_link_container.dart';

abstract class UsefulLinksState extends Equatable {
  const UsefulLinksState();

  @override
  List<Object> get props => [];
}

class UsefulLinksUninitialized extends UsefulLinksState {}

class UsefulLinksLoading extends UsefulLinksState {}

class UsefulLinksLoaded extends UsefulLinksState {
  const UsefulLinksLoaded(this.container);

  final UsefulLinkContainer container;

  @override
  List<Object> get props => [container];
}

class UsefulLinksLoadingError extends UsefulLinksState {}
