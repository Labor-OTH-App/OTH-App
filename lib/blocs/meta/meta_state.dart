import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/meta_data.dart';

abstract class MetaDataState extends Equatable {
  const MetaDataState();

  @override
  List<Object> get props => [];
}

class MetaDataUninitialized extends MetaDataState {}

class MetaDataLoading extends MetaDataState {}

class MetaDataLoaded extends MetaDataState {
  const MetaDataLoaded(this.metaData);

  final MetaData metaData;

  @override
  List<Object> get props => [metaData];
}

class MetaDataLoadingError extends MetaDataState {}
