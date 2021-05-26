import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/services/election_service.dart';

class ElectionRepository {

  ElectionService _electionService;

  ElectionRepository._() {
    _electionService = ElectionService();
  }

  static final ElectionRepository instance = ElectionRepository._();

  Future<ElectionInfo> fetchElectionInfo() async {
    return _electionService.fetchElectionInfo();
  }

  Future<ElectionInfo> fetchElectionInfoLive() async {
    return _electionService.fetchElectionInfoLive();
  }
}