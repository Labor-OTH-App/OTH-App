import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_filter.dart';

abstract class MetaDataEvent extends Equatable {
  const MetaDataEvent();

  @override
  List<Object> get props => [];
}

class InitMetaData extends MetaDataEvent {}

class UpdateSelectedJobFilter extends MetaDataEvent {
  const UpdateSelectedJobFilter(this.jobFilter);

  final JobFilter jobFilter;

  @override
  List<Object> get props => [jobFilter];
}
