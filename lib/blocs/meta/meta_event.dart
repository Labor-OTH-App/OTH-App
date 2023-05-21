import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_filter.dart';

abstract class MetaDataEvent extends Equatable {
  const MetaDataEvent();

  @override
  List<Object> get props => [];
}

class InitMetaData extends MetaDataEvent {}

class UpdateSelectedJobFilter extends MetaDataEvent {
  const UpdateSelectedJobFilter(this._jobFilter);

  final JobFilter _jobFilter;

  JobFilter get jobFilter => _jobFilter;
}
