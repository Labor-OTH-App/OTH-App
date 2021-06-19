class Lecture {
  String name;
  String shortName;

  Lecture(this.name, this.shortName);

  Lecture.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.shortName = data["shortName"];
  }

  Map<String, dynamic> toMap() => {
        "name": name,
        "shortName": shortName,
      };
}
