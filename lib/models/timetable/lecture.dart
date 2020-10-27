class Lecture {
  String name;

  Lecture(this.name);

  Lecture.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
  };
}