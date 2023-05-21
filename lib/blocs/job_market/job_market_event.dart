import 'package:equatable/equatable.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/models/job_market/job_location.dart';

abstract class JobMarketEvent extends Equatable {
  const JobMarketEvent();

  @override
  List<Object> get props => [];
}

class InitJobMarket extends JobMarketEvent {}

class UpdateJobMarket extends JobMarketEvent {
  // Make it possible to pass the set filters to the event to fetch them later
  // in the BloC
  const UpdateJobMarket({
    String faculty = '',
    List<int> type,
    List<int> industries,
    String jobTitle = '',
    String country = '',
    String company = '',
    JobLocation location,
    DateTime since,
    int max = 20,
  })  : _faculty = faculty,
        _type = type,
        _industries = industries,
        _jobTitle = jobTitle,
        _country = country,
        _company = company,
        _location = location,
        _since = since,
        _max = max;

  final String _faculty;
  final List<int> _type;
  final List<int> _industries;
  final String _jobTitle;
  final String _country;
  final String _company;
  final JobLocation _location;
  final DateTime _since;
  final int _max;

  String get faculty => _faculty;

  List<int> get type => _type;

  List<int> get industries => _industries;

  String get jobTitle => _jobTitle;

  String get country => _country;

  String get company => _company;

  JobLocation get location => _location;

  DateTime get since => _since;

  int get max => _max;
}

class UpdateFavoriteStatus extends JobMarketEvent {
  const UpdateFavoriteStatus(this._jobItem);

  final JobItem _jobItem;

  JobItem get jobItem => _jobItem;
}

class DeleteFavorites extends JobMarketEvent {}
