class RoomTime {
  RoomTime({
    this.start,
    this.end,
  });

  factory RoomTime.fromJson(Map<String, dynamic> data) => RoomTime(
        start: data['start'],
        end: data['end'],
      );

  final String start;
  final String end;

  Map<String, dynamic> toMap() => {'start': start, 'end': end};
}
