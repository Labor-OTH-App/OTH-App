import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/services/election_service.dart';

class ElectionRepository {
  ElectionRepository._() {
    _electionService = ElectionService();
  }

  ElectionService _electionService;

  static final ElectionRepository instance = ElectionRepository._();

  Future<ElectionInfo> fetchElectionInfo() async =>
      _electionService.fetchElectionInfo();

  Future<List<Candidate>> getCandidates() async =>
      _electionService.getCandidates();

  Future<Candidate> getCandidateById(int id) async =>
      _electionService.getCandidateById(id);
}
