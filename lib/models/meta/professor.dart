class Professor {
  String id;
  String name;
  String foreName;
  String longName;
  String title;

  Professor({this.id, this.name, this.foreName, this.longName, this.title});

  Professor.fromJson(Map<String, dynamic> data) {
    this.id = data["id"].toString();
    this.name = data["name"];
    this.foreName = data["foreName"];
    this.longName = data["longName"];
    this.title = data["title"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "foreName": foreName,
        "longName": longName,
        "title": title,
      };
}
