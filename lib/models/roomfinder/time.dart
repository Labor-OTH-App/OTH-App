class RoomTime {
  String start; //DateTime
  String end;

  RoomTime(this.start, this.end);

  RoomTime.fromJson(Map<String, dynamic> data){
    this.start = data["Start"];
    this.end = data["End"];
  }

  Map<String, dynamic> toMap() => {
    "Start" : start,
    "End" : end
  };
}