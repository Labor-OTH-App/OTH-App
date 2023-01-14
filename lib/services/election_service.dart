import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/services/base_service.dart';

class ElectionService {
  final BaseService _baseService = BaseService();

  Future<ElectionInfo> fetchElectionInfo() async {
    try {
      final Response<dynamic> response =
          await _baseService.get(APIConfig.electionInfoApi);
      final ElectionInfo info = ElectionInfo.fromJson(response.data);
      return info;
    } on DioError catch (error, stacktrace) {
      AppLogger.e('Error while fetching election info.', error, stacktrace);

      return Future.error(error);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while fetching election info.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<List<Candidate>> getCandidates() async {
    try {
      final Response<dynamic> response =
          await _baseService.get(APIConfig.electionCandidatesApi);
      final List<dynamic> candidatesRaw = List.from(response.data);
      final List<Candidate> candidates =
          candidatesRaw.map((job) => Candidate.fromJson(job)).toList();
      return candidates;
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while getting cadidates.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<Candidate> getCandidateById(int id) async {
    final Response<dynamic> response =
        await _baseService.get('${APIConfig.electionCandidatesApi}/$id');
    return Candidate.fromJson(response.data);
  }
}
