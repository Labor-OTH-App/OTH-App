// To parse this JSON data, do
//
//     final jobFilter = jobFilterFromMap(jsonString);

import 'dart:convert';

import 'package:oth_app/models/meta/faculty.dart';

import 'job_filter_options.dart';

JobFilter jobFilterFromMap(String str) => JobFilter.fromMap(json.decode(str));

String jobFilterToMap(JobFilter data) => json.encode(data.toMap());

class JobFilter {
  JobFilter({
    this.jobTitle,
    this.jobType,
    this.faculty,
    this.industries,
    this.country
  });

  String jobTitle;
  JobType jobType;
  Faculty faculty;
  List<JobIndustry> industries;
  String country;

  factory JobFilter.fromMap(Map<String, dynamic> json) => JobFilter(
    jobTitle: json["jobtitle"],
    industries: json["industries"] == null ? new List() : List<JobIndustry>.from(json["industries"].map((x) => JobIndustry.fromJson(x))),
    jobType: json["jobtype"] == null ? null : JobType.fromJson(json["jobtype"]),
    country: json["country"],
    faculty: json["faculty"] == null ? null : Faculty.fromJson(json["faculty"]),
  );

  Map<String, dynamic> toMap() => {
    "jobtitle" : jobTitle,
    "industries": List<dynamic>.from(industries.map((x) => x.toJson())),
    "jobtype": jobType==null ? null : jobType.toJson(),
    "country": country,
    "faculty": faculty==null ? null : faculty.toMap(),
  };
}
