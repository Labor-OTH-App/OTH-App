import 'dart:ui';

import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/services/election_service.dart';

class ElectionRepository {

  ElectionService _electionService;

  ElectionRepository._() {
    _electionService = ElectionService();
  }

  static final ElectionRepository instance = ElectionRepository._();

  Future<List<Candidate>> getCandidates() async {
    return await _electionService.getCandidates();
  }

  Future<Candidate> getCandidateById(int id) async {
    return await _electionService.getCandidateById(id);
  }
}
