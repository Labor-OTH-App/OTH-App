import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/meta/meta_data.dart';

abstract class MetaDataState extends Equatable {
  const MetaDataState();

  @override
  List<Object> get props => [];
}

class MetaDataUninitialized extends MetaDataState {}

class MetaDataLoading extends MetaDataState {}

class MetaDataLoaded extends MetaDataState {
  final MetaData metaData;
  final JobFilterOptions jobFilterOptions;
  final JobFilter selectedFilter;

  const MetaDataLoaded(
    this.metaData,
    this.jobFilterOptions,
    this.selectedFilter,
  );

  @override
  List<Object> get props => [metaData, jobFilterOptions, selectedFilter];
}

class MetaDataLoadingError extends MetaDataState {}
