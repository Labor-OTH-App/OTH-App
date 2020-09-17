class JobFilter{

  List<JobIndustry> industries;
  List<JobType> jobTypes;
  List<String> countries;
  List<String> companies;

  JobFilter(this.industries, this.jobTypes, this.countries, this.companies);

  JobFilter.fromJson(Map<String, dynamic> data){
    this.industries = data["industries"];
    this.jobTypes = data["jobtypes"];
    this.countries = data["countries"];
    this.companies = data["companies"];
  }

  Map<String, dynamic> toMap() => {
    "industries" : industries,
    "jobtypes" : jobTypes,
    "countries" : countries,
    "companies" : companies,
  };
}

class JobIndustry{
  int id;
  String identifier;

  JobIndustry(this.id, this.identifier);

  JobIndustry.fromJson(Map<String, dynamic> data){
    this.id = int.parse(data["id"]);
    this.identifier = data["identifier"];
  }
}

class JobType{
  int id;
  String identifier;

  JobType(this.id, this.identifier);

  JobType.fromJson(Map<String, dynamic> data){
    this.id = int.parse(data["id"]);
    this.identifier = data["identifier"];
  }
}
