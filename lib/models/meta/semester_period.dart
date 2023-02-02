class SemesterPeriod {
  SemesterPeriod(this.name, this.start, this.end);

  SemesterPeriod.fromJson(Map<String, dynamic> data) {
    name = data['name'];
    start = DateTime.parse(data['start']);
    end = DateTime.parse(data['end']);
  }

  String name;
  DateTime start;
  DateTime end;
}
