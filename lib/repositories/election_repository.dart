import 'package:oth_app/services/election_service.dart';

class ElectionRepository {

  ElectionService _electionService;

  ElectionRepository._() {
    _electionService = ElectionService();
  }

  static final ElectionRepository instance = ElectionRepository._();

  Future<List> fetchElectionTypes() async {
    return _electionService.fetchElectionTypes();
  }
}