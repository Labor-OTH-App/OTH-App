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
  const MetaDataLoaded(
    this._metaData,
    this._jobFilterOptions,
    this._selectedFilter,
  );

  final MetaData _metaData;
  final JobFilterOptions _jobFilterOptions;
  final JobFilter _selectedFilter;

  MetaData get metaData => _metaData;

  JobFilterOptions get jobFilterOptions => _jobFilterOptions;

  JobFilter get selectedFilter => _selectedFilter;
}

class MetaDataLoadingError extends MetaDataState {}
