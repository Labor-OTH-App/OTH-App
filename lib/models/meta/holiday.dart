class Holiday {
  String name;
  String longName;
  DateTime start;
  DateTime end;

  Holiday(this.name, this.longName, this.start, this.end);

  Holiday.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.longName = data["longName"];
    this.start = DateTime.parse(data["startDate"]);
    this.end = DateTime.parse(data["endDate"]);
  }
}
