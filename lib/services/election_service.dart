import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/services/base_service.dart';

class ElectionService {
  BaseService _baseService = BaseService();

  Future<List<Candidate>> getCandidates() async {
    try {
      final dynamic response =
          await _baseService.get(APIConfig.ELECTION_CANDIDATES_API);
      print("hereabc");
      List candidatesRaw = List.from(response.data);
      List<Candidate> candidates =
      candidatesRaw.map((job) => Candidate.fromJson(job)).toList();
      return candidates;
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<Candidate> getCandidateById(int id) async {
      final response = await _baseService.get(APIConfig.ELECTION_CANDIDATES_API + "/$id");
      return Candidate.fromJson(response.data);
  }

}
