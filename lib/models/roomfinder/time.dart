class RoomTime {
  String start; //DateTime
  String end;

  RoomTime(this.start, this.end);

  RoomTime.fromJson(Map<String, dynamic> data) {
    start = data['start'];
    end = data['end'];
  }

  Map<String, dynamic> toMap() => {'start': start, 'end': end};
}
