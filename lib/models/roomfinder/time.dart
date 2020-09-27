class RoomTime {
  String start; //DateTime
  String end;

  RoomTime(this.start, this.end);

  RoomTime.fromJson(Map<String, dynamic> data){
    this.start = data["start"];
    this.end = data["end"];
  }

  Map<String, dynamic> toMap() => {
    "start" : start,
    "end" : end
  };
}