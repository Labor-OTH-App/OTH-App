import 'package:oth_app/data/job_market_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_location.dart';
import 'package:oth_app/services/job_market_service.dart';

class JobMarketRepository {
  JobMarketStore _jobMarketStore;
  JobMarketService _jobMarketService;

  JobMarketRepository._() {
    _jobMarketStore = JobMarketStore.instance;
    _jobMarketService = JobMarketService();
  }

  static final JobMarketRepository instance = JobMarketRepository._();

  Future<JobFilter> getJobMarketInformation() async {
    return await _jobMarketService.getJobMarketInformation();
  }

  Future<List<JobItem>> getJobs({String faculty : '', List<int> type, List<int> industry, String text : '', String country : '', String company : '', JobLocation location, DateTime since, int max = 20 }) async {
    return await _jobMarketService.getJobs(
      faculty: faculty,
      type: type,
      industry: industry,
      text: text,
      country: country,
      company: company,
      location: location,
      since: since,
      max: max
    );
  }

  Future<JobItem> getJobById(int jobId) async {
    if (jobId > 0)
      return await _jobMarketService.getJobById(jobId);
    else
      return Future.error(Exception("jobId muss > 0 sein"));
  }

  Future<int> getNewJobs(DateTime since) async {
    return await _jobMarketService.getNewJobs(since);
  }
}