import 'package:equatable/equatable.dart';


abstract class MetaDataEvent extends Equatable {
  const MetaDataEvent();

  @override
  List<Object> get props => [];
}

class InitMetaData extends MetaDataEvent {}
