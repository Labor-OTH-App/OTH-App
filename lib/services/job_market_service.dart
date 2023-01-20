import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/models/job_market/job_location.dart';
import 'package:oth_app/services/base_service.dart';

class JobMarketService {
  final BaseService _baseService = BaseService();

  final apiUrl = APIConfig.prodApiUrl + APIConfig.apiVersionPath;

  final dateFormat = DateFormat('yyyy-MM-dd');

  Future<JobFilterOptions> getJobMarketInformation() async {
    try {
      final response = await _baseService.get(apiUrl + APIConfig.jobMarketInfo);
      return JobFilterOptions.fromJson(response.data);
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while getting job market information.',
        error,
        stacktrace,
      );
      return Future.error(error);
    }
  }

  Future<List<JobItem>> getJobs({
    String faculty = '',
    List<int> type,
    List<int> industry,
    String text = '',
    String country = '',
    String company = '',
    JobLocation location,
    DateTime since,
    int max = 20,
  }) async {
    try {
      final Map<String, dynamic> payload = {'max': max};

      if (faculty.isNotEmpty) {
        payload['faculty'] = faculty;
      }
      if (type != null && type.isNotEmpty) {
        payload['type'] = type;
      }
      if (industry != null && industry.isNotEmpty) {
        payload['industry'] = industry;
      }
      if (text.isNotEmpty) {
        payload['text'] = text;
      }
      if (country.isNotEmpty) {
        payload['country'] = country;
      }
      if (company.isNotEmpty) {
        payload['company'] = company;
      }
      if (location != null) {
        payload['location'] = location.toMap();
      }
      if (since != null) {
        payload['since'] = dateFormat.format(since);
      }

      final response = await _baseService.post(
        apiUrl + APIConfig.jobMarketListJobs,
        payload,
      );

      final List<dynamic> rawJobs = List.from(response.data);

      final List<JobItem> jobItems =
          rawJobs.map((job) => JobItem.fromJson(job)).toList();

      return jobItems;
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while getting jobs.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<JobItemDetails> getJobById(int jobId) async {
    try {
      final response = await _baseService
          .get('$apiUrl${APIConfig.jobMarketListJobs}/$jobId');

      return JobItemDetails.fromJson(response.data);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while getting job with id $jobId.', error, stacktrace);
      return Future.error(error);
    }
  }

  Future<int> getNewJobs(DateTime since) async {
    try {
      final queryParameters = {'since': dateFormat.format(since)};

      final response = await _baseService
          .get(apiUrl + APIConfig.jobMarketNewJobs, query: queryParameters);

      return response.data;
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while getting new jobs since $since.',
        error,
        stacktrace,
      );
      return Future.error(error);
    }
  }
}
