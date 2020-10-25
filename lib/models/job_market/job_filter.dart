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
    this.jobTitle,
    this.jobType,
    this.faculty,
    this.industry,
    this.country
  });

  String jobTitle;
  JobType jobType;
  Faculty faculty;
  JobIndustry industry;
  String country;

  factory JobFilter.fromMap(Map<String, dynamic> json) => JobFilter(
    jobTitle: json["jobtitle"],
    industry: json["industry"] == null ? null : JobIndustry.fromJson(json["industry"]),
    jobType: json["jobtype"] == null ? null : JobType.fromJson(json["jobtype"]),
    country: json["country"],
    faculty: json["faculty"] == null ? null : Faculty.fromJson(json["faculty"]),
  );

  Map<String, dynamic> toMap() => {
    "jobtitle" : jobTitle,
    "industry": industry==null ? null :  industry.toJson(),
    "jobtype": jobType==null ? null : jobType.toJson(),
    "country": country,
    "faculty": faculty==null ? null : faculty.toMap(),
  };
}
