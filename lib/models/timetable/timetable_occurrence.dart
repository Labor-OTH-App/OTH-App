class TimetableOccurrence {
  TimetableOccurrence({
    this.id,
    this.name,
    this.shortName,
    this.professor,
    this.startTime,
    this.endTime,
    this.room,
    this.eventNote,
    this.exercise,
  });

  factory TimetableOccurrence.fromJson(Map<String, dynamic> data) =>
      TimetableOccurrence(
        id: data['id'],
        name: data['name'],
        shortName: data['shortName'],
        professor: data['professor'],
        startTime: DateTime.parse(data['startTime']),
        endTime: DateTime.parse(data['endTime']),
        room: data['room'],
        eventNote: data['eventNote'] ?? '',
        exercise: data['exercise'],
      );

  final String id;
  final String name;

  // changeable
  String shortName;
  String professor;
  DateTime startTime;
  DateTime endTime;
  String room;
  String eventNote;
  bool exercise;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'professor': professor,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'room': room,
        'eventNote': eventNote,
        'exercise': exercise,
      };
}
