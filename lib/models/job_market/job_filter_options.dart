import 'dart:convert';

import 'package:oth_app/models/meta/faculty.dart';

JobFilterOptions welcomeFromJson(String str) =>
    JobFilterOptions.fromJson(json.decode(str));

String welcomeToJson(JobFilterOptions data) => json.encode(data.toJson());

class JobFilterOptions {
  JobFilterOptions({
    this.industries,
    this.jobTypes,
    this.countries,
    this.companies,
    this.faculties,
  });

  factory JobFilterOptions.fromJson(Map<String, dynamic> json) =>
      JobFilterOptions(
        industries: List<dynamic>.of(json['industries'])
            .map<JobIndustry>((x) => JobIndustry.fromJson(x))
            .toList(),
        jobTypes: List<dynamic>.of(json['jobtypes'])
            .map<JobType>((x) => JobType.fromJson(x))
            .toList(),
        countries: List<String>.from(json['countries']),
        companies: List<String>.from(json['companies']),
      );

  final List<JobIndustry> industries;
  final List<JobType> jobTypes;
  final List<String> countries;
  final List<String> companies;

  // changeable
  List<Faculty> faculties;

  Map<String, dynamic> toJson() => {
        'industries': List<dynamic>.from(industries.map((x) => x.toJson())),
        'jobtypes': List<dynamic>.from(jobTypes.map((x) => x.toJson())),
        'countries': List<dynamic>.from(countries),
        'companies': List<dynamic>.from(companies),
      };
}

class JobType {
  JobType({
    this.id,
    this.identifier,
  });

  factory JobType.fromJson(Map<String, dynamic> json) => JobType(
        id: json['id'],
        identifier: json['identifier'],
      );

  int id;
  String identifier;

  Map<String, dynamic> toJson() => {
        'id': id,
        'identifier': identifier,
      };
}

class JobIndustry {
  JobIndustry({
    this.id,
    this.identifier,
  });

  factory JobIndustry.fromJson(Map<String, dynamic> json) => JobIndustry(
        id: json['id'],
        identifier: json['identifier'],
      );

  int id;
  String identifier;

  Map<String, dynamic> toJson() => {
        'id': id,
        'identifier': identifier,
      };
}
