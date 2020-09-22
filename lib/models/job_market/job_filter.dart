// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

JobFilter welcomeFromJson(String str) => JobFilter.fromJson(json.decode(str));

String welcomeToJson(JobFilter data) => json.encode(data.toJson());

class JobFilter {
  JobFilter({
    this.industries,
    this.jobtypes,
    this.countries,
    this.companies,
  });

  List<JobIndustry> industries;
  List<JobType> jobtypes;
  List<String> countries;
  List<String> companies;

  factory JobFilter.fromJson(Map<String, dynamic> json) => JobFilter(
    industries: List<JobIndustry>.from(json["industries"].map((x) => JobIndustry.fromJson(x))),
    jobtypes: List<JobType>.from(json["jobtypes"].map((x) => JobType.fromJson(x))),
    countries: List<String>.from(json["countries"].map((x) => x)),
    companies: List<String>.from(json["companies"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "industries": List<dynamic>.from(industries.map((x) => x.toJson())),
    "jobtypes": List<dynamic>.from(jobtypes.map((x) => x.toJson())),
    "countries": List<dynamic>.from(countries.map((x) => x)),
    "companies": List<dynamic>.from(companies.map((x) => x)),
  };
}

class JobType {
  JobType({
    this.id,
    this.identifier,
  });

  int id;
  String identifier;

  factory JobType.fromJson(Map<String, dynamic> json) => JobType(
    id: json["id"],
    identifier: json["identifier"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "identifier": identifier,
  };
}

class JobIndustry {
  JobIndustry({
    this.id,
    this.identifier,
  });

  int id;
  String identifier;

  factory JobIndustry.fromJson(Map<String, dynamic> json) => JobIndustry(
    id: json["id"],
    identifier: json["identifier"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "identifier": identifier,
  };
}

