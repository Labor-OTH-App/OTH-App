class Lecture {

  Lecture(this.name, this.shortName);

  Lecture.fromJson(Map<String, dynamic> data) {
    name = data['name'];
    shortName = data['shortName'];
  }
  String name;
  String shortName;

  Map<String, dynamic> toMap() => {
        'name': name,
        'shortName': shortName,
      };
}
