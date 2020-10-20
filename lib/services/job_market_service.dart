import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/models/job_market/job_location.dart';
import 'package:oth_app/services/base_service.dart';

class JobMarketService {
  BaseService _baseService = BaseService();

  final apiUrl = APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;

  final dateFormat = DateFormat("yyyy-MM-dd");

  Future<List<int>> getDetailPdf(String pdfUrl) async {
    final response = await _baseService.get(pdfUrl);

    return utf8.encode(response.data);
  }

  Future<JobFilterOptions> getJobMarketInformation() async {
    try {
      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_INFO);

      JobFilterOptions filter;

      filter = JobFilterOptions.fromJson(response.data);

      return filter;

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<List<JobItem>> getJobs({String faculty : '', List<int> type, List<int> industry, String text : '', String country : '', String company : '', JobLocation location, DateTime since, int max = 20 }) async {
    try {
      Map<String, dynamic> payload = {"max": max};

      if (faculty.isNotEmpty) payload["faculty"] = faculty;
      if (type != null ) payload["type"] = type;
      if (industry != null) payload["industry"] = industry;
      if (text.isNotEmpty) payload["text"] = text;
      if (country.isNotEmpty) payload["country"] = country;
      if (company.isNotEmpty) payload["company"] = company;
      if (location != null) payload["location"] = location.toMap();
      if (since != null) payload["since"] = dateFormat.format(since);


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

  Future<JobItemDetails> getJobById(int jobId) async
  {
    try {
      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_LIST_JOBS + "/$jobId");

      return JobItemDetails.fromJson(response.data);

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

  Future<int> getNewJobs(DateTime since) async {
    try {
      var queryParameters = {
        "since": dateFormat.format(since)
      };

      final response = await _baseService.get(apiUrl + APIConfig.JOB_MARKET_NEW_JOBS, query: queryParameters);

      return response.data;
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }
}
