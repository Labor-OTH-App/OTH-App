// To parse this JSON data, do
//
//     final jobFilter = jobFilterFromMap(jsonString);

import 'dart:convert';

import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/meta/faculty.dart';

JobFilter jobFilterFromMap(String str) => JobFilter.fromMap(json.decode(str));

String jobFilterToMap(JobFilter data) => json.encode(data.toMap());

class JobFilter {
  JobFilter(
      {this.jobTitle,
      this.jobTypes,
      this.faculty,
      this.industries,
      this.country});

  String jobTitle;
  List<JobType> jobTypes;
  Faculty faculty;
  List<JobIndustry> industries;
  String country;

  factory JobFilter.fromMap(Map<String, dynamic> json) => JobFilter(
        jobTitle: json['jobtitle'],
        industries: json['industries'] == null
            ? List.empty(growable: true)
            : List<JobIndustry>.from(
                json['industries'].map((x) => JobIndustry.fromJson(x))),
        jobTypes: json['jobtypes'] == null
            ? List.empty(growable: true)
            : List<JobType>.from(
                json['jobtypes'].map((x) => JobType.fromJson(x))),
        country: json['country'],
        faculty:
            json['faculty'] == null ? null : Faculty.fromJson(json['faculty']),
      );

  Map<String, dynamic> toMap() => {
        'jobtitle': jobTitle,
        'industries': List<dynamic>.from(industries.map((x) => x.toJson())),
        'jobtypes': List<dynamic>.from(jobTypes.map((x) => x.toJson())),
        'country': country,
        'faculty': faculty?.toMap(),
      };
}
