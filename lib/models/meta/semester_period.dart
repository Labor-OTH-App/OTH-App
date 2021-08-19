class SemesterPeriod {
  String name;
  DateTime start;
  DateTime end;

  SemesterPeriod(this.name, this.start, this.end);

  SemesterPeriod.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.start = DateTime.parse(data["start"]);
    this.end = DateTime.parse(data["end"]);
  }
}
