class RoomTime {
  DateTime start; //DateTime
  DateTime end;

  RoomTime(this.start, this.end);

  RoomTime.fromJson(Map<String, dynamic> data){
    this.start = DateTime(data["Start"]);
    this.end = DateTime(data["End"]);
  }

  Map<String, dynamic> toMap() => {
    "Start" : start.toIso8601String(),
    "End" : end.toIso8601String()
  };
}