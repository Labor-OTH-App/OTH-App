class RoomTime {

  RoomTime(this.start, this.end);

  RoomTime.fromJson(Map<String, dynamic> data) {
    start = data['start'];
    end = data['end'];
  }
  String start; //DateTime
  String end;

  Map<String, dynamic> toMap() => {'start': start, 'end': end};
}
