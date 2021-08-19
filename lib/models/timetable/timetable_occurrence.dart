class TimetableOccurrence {
  String id;
  String name;
  String shortName;
  String professor;
  DateTime startTime;
  DateTime endTime;
  String room;
  String eventNote;
  bool exercise;

  TimetableOccurrence(
      {this.id,
      this.name,
      this.shortName,
      this.professor,
      this.startTime,
      this.endTime,
      this.room,
      this.eventNote,
      this.exercise});

  TimetableOccurrence.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.name = data["name"];
    this.shortName = data["shortName"];
    this.professor = data["professor"];
    this.startTime = DateTime.parse(data["startTime"]);
    this.endTime = DateTime.parse(data["endTime"]);
    this.room = data["room"];
    this.eventNote = data["eventNote"] ?? "";
    this.exercise = data["exercise"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "shortName": shortName,
        "professor": professor,
        "startTime": startTime.toIso8601String(),
        "endTime": endTime.toIso8601String(),
        "room": room,
        "eventNote": eventNote,
        "exercise": exercise,
      };
}
