class TimetableOccurrence {
  String id;
  String name;
  String professor;
  DateTime startTime;
  DateTime endTime;
  String room;
  String eventNote;

  TimetableOccurrence({this. id, this.name, this.professor, this.startTime, this.endTime, this.room, this.eventNote});
  TimetableOccurrence.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.name = data["name"];
    this.professor = data["professor"];
    this.startTime = DateTime.parse(data["startTime"]);
    this.endTime = DateTime.parse(data["endTime"]);
    this.room = data["room"];
    this.eventNote = data["eventNote"];
  }

  Map<String, dynamic> toMap() => {
    "id": id,
    "name" : name,
    "professor" : professor,
    "startTime" : startTime.toIso8601String(),
    "endTime" : endTime.toIso8601String(),
    "room" : room,
    "eventNote" : eventNote,
  };
}