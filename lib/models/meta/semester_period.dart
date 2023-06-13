class SemesterPeriod {
  SemesterPeriod({
    this.name,
    this.start,
    this.end,
  });

  factory SemesterPeriod.fromJson(Map<String, dynamic> data) => SemesterPeriod(
        name: data['name'],
        start: DateTime.parse(data['start']),
        end: DateTime.parse(data['end']),
      );

  final String name;
  final DateTime start;
  final DateTime end;
}
