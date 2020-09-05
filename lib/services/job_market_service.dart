import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_location.dart';
import 'package:oth_app/services/base_service.dart';

class JobMarketService {
  BaseService _baseService = BaseService();
  final apiUrl = APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;

  Future<Map<String, dynamic>> getJobMarketInformation() async {
    try {
      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_INFO);

      return response.data;

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<List<JobItem>> getJobs({String faculty : '', List<int> type, List<int> industry, String text : '', String country : '', String company : '', JobLocation location, DateTime since, int max = 20 }) async {
    try {
      Map<String, dynamic> payload = {
        "faculty": faculty,
        "type": type,
        "industry": industry,
        "text": text,
        "country": country,
        "company": company,
        "location": location == null ? null : location.toMap(),
        "since": since,
        "max": max
      };

      final response = await _baseService.post(apiUrl + APIConfig.JOB_MARKET_LIST_JOBS, payload);

      List rawJobs = List.from(response.data);

      List<JobItem> jobItems = rawJobs.map((job) => JobItem.fromJson(job)).toList();

      return jobItems;

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<JobItem> getJobById(int jobId) async {
    try {
      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_LIST_JOBS + "/$jobId");

      return JobItem.fromJson(response.data);

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<List<JobItem>> getNewJobs(DateTime since) async {
    try {
      var queryParameters = {
        "since": since.toString()
      };

      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_NEW_JOBS, query: queryParameters);

      List rawNewJobs = List.from(response.data);

      List<JobItem> newJobs = rawNewJobs.map((job) => JobItem.fromJson(job)).toList();

      return newJobs;
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }

  }
}
