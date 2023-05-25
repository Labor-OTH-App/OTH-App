class Lecture {
  Lecture({
    this.name,
    this.shortName,
  });

  factory Lecture.fromJson(Map<String, dynamic> data) => Lecture(
        name: data['name'],
        shortName: data['shortName'],
      );

  final String name;
  final String shortName;

  Map<String, dynamic> toMap() => {
        'name': name,
        'shortName': shortName,
      };
}
