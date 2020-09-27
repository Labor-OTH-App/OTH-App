// To parse this JSON data, do
//
//     final jobFilter = jobFilterFromMap(jsonString);

import 'dart:convert';

import 'job_filter_options.dart';

JobFilter jobFilterFromMap(String str) => JobFilter.fromMap(json.decode(str));

String jobFilterToMap(JobFilter data) => json.encode(data.toMap());

class JobFilter {
  JobFilter({
    this.industry,
    this.jobType,
    this.country,
    this.company,
  });

  JobIndustry industry;
  JobType jobType;
  String country;
  String company;

  factory JobFilter.fromMap(Map<String, dynamic> json) => JobFilter(
    industry: JobIndustry.fromJson(json["industry"]),
    jobType: JobType.fromJson(json["jobtype"]),
    country: json["country"],
    company: json["company"],
  );

  Map<String, dynamic> toMap() => {
    "industry": industry.toJson(),
    "jobtype": jobType.toJson(),
    "country": country,
    "company": company,
  };
}