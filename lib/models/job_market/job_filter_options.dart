import 'dart:convert';

import 'package:oth_app/models/meta/faculty.dart';

JobFilterOptions welcomeFromJson(String str) => JobFilterOptions.fromJson(json.decode(str));

String welcomeToJson(JobFilterOptions data) => json.encode(data.toJson());

class JobFilterOptions {
  JobFilterOptions({
    this.industries,
    this.jobTypes,
    this.countries,
    this.companies,
    this.faculties,
  });

  List<JobIndustry> industries;
  List<JobType> jobTypes;
  List<String> countries;
  List<String> companies;
  List<Faculty> faculties;

  factory JobFilterOptions.fromJson(Map<String, dynamic> json) => JobFilterOptions(
    industries: List<JobIndustry>.from(json["industries"].map((x) => JobIndustry.fromJson(x))),
    jobTypes: List<JobType>.from(json["jobtypes"].map((x) => JobType.fromJson(x))),
    countries: List<String>.from(json["countries"].map((x) => x)),
    companies: List<String>.from(json["companies"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "industries": List<dynamic>.from(industries.map((x) => x.toJson())),
    "jobtypes": List<dynamic>.from(jobTypes.map((x) => x.toJson())),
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

  static List<int> toIdList(List<JobIndustry> list){
    var idList = new List<int>();

    for(int i = 0; i < list.length; i++){
      idList.add(list[i].id);
    }
    return idList;
  }
}

