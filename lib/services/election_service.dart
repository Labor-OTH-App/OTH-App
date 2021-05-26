import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/services/base_service.dart';

class ElectionService {

  String STAGING_ELECTION_URL = "https://im-vm-031-staging.othr.de/v1/election";
  String ELECTION_URL_LIVE = "https://im-vm-031.othr.de/v1/election";
  BaseService _baseService = BaseService();

  Future<ElectionInfo> fetchElectionInfo() async {
    try {
      final response = await _baseService.get(STAGING_ELECTION_URL);
      ElectionInfo info = ElectionInfo.fromJson(response.data);
      return info;
    }
    on DioError catch (error, stacktrace) {
      print(error);
      print(stacktrace);

      if (error.response.statusCode == 404) {
        return Future.error(error);
      }
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<ElectionInfo> fetchElectionInfoLive() async {
    try {
      final response = await _baseService.get(STAGING_ELECTION_URL);
      ElectionInfo info = ElectionInfo.fromJson(response.data);
      return info;
    }
    on DioError catch (error, stacktrace) {
      print(error);
      print(stacktrace);

      if (error.response.statusCode == 404) {
        return Future.error(error);
      }
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }
}