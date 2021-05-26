import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/election/election_info.dart';

import 'base_service.dart';

class ElectionService {
  BaseService _baseService = BaseService();

  Future<ElectionInfo> getElectionInfo() async {
    try {
      final dynamic res = await _baseService.get(APIConfig.ELECTION_INFO);
      return ElectionInfo.fromJson(res.data);
    }
    on DioError catch (error, stacktrace){
      print(error);
      print(stacktrace);
      return null;
    }
  }
}