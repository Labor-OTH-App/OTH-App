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
      final response = await _baseService.get(APIConfig.ELECTION_INFO_API);
      ElectionInfo info = ElectionInfo.fromJson(response.data);
      return info;
    } on DioError catch (error, stacktrace) {
      AppLogger.e('Error while fetching election info.', error, stacktrace);

      return Future.error(error);
    } catch (error, stacktrace) {
      AppLogger.e('Error while fetching election info.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<List<Candidate>> getCandidates() async {
    try {
      final dynamic response =
          await _baseService.get(APIConfig.ELECTION_CANDIDATES_API);
      List candidatesRaw = List.from(response.data);
      List<Candidate> candidates =
          candidatesRaw.map((job) => Candidate.fromJson(job)).toList();
      return candidates;
    } catch (error, stacktrace) {
      AppLogger.e('Error while getting cadidates.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<Candidate> getCandidateById(int id) async {
    final response =
        await _baseService.get(APIConfig.ELECTION_CANDIDATES_API + '/$id');
    return Candidate.fromJson(response.data);
  }
}
