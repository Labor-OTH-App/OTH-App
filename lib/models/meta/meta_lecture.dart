class MetaLecture {
  int id;
  String name;
  String longName;

  MetaLecture(this.id, this.name, this.longName);

  MetaLecture.fromJson(Map<String, dynamic> data) {
    this.id = data["id"] as int;
    this.name = data["name"];
    this.longName = data["longName"];
  }
}