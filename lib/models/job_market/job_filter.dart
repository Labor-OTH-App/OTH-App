// To parse this JSON data, do
//
//     final jobFilter = jobFilterFromMap(jsonString);

import 'dart:convert';

import 'package:oth_app/models/news_feed/faculty.dart';

import 'job_filter_options.dart';

JobFilter jobFilterFromMap(String str) => JobFilter.fromMap(json.decode(str));

String jobFilterToMap(JobFilter data) => json.encode(data.toMap());

class JobFilter {
  JobFilter({
    this.industry,
    this.jobType,
    this.country,
    this.company,
    this.faculty,
  });

  JobIndustry industry;
  JobType jobType;
  String country;
  String company;
  Faculty faculty;

  factory JobFilter.fromMap(Map<String, dynamic> json) => JobFilter(
    industry: JobIndustry.fromJson(json["industry"]),
    jobType: JobType.fromJson(json["jobtype"]),
    country: json["country"],
    company: json["company"],
    faculty: Faculty.fromJson(json["faculty"]),
  );

  Map<String, dynamic> toMap() => {
    "industry": industry.toJson(),
    "jobtype": jobType.toJson(),
    "country": country,
    "company": company,
    "faculty": faculty.toMap(),
  };
}