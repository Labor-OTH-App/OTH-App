import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class Occurrence {
  Occurrence({
    this.id,
    this.exercise,
    this.room,
    this.startTime,
    this.endTime,
    this.repetition,
    this.timetableOccurrences,
    this.isDeleted,
    this.reminder,
  });

  factory Occurrence.fromJson(Map<String, dynamic> data) => Occurrence(
        id: data['id'],
        exercise: data['exercise'],
        room: data['room'],
        startTime: DateTime.parse(data['startTime']),
        endTime: DateTime.parse(data['endTime']),
        repetition: _enumDecode(repetitionEnumMap, data['repetition']),
        timetableOccurrences: List<dynamic>.of(data['timetableOccurrences'])
            .map<TimetableOccurrence>(
              (event) => TimetableOccurrence.fromJson(event),
            )
            .toList(),
        isDeleted: data['isDeleted'],
        reminder: data['reminder'],
      );

  static Repetition _enumDecode<Repetition>(
    Map<Repetition, int> enumValues,
    int source, {
    Repetition unknownValue,
  }) {
    if (source == null) {
      throw ArgumentError('A value must be provided. Supported values: '
          '${enumValues.values.join(', ')}');
    }
    final value = enumValues.entries
        .singleWhere((e) => e.value == source, orElse: () => null)
        ?.key;

    if (value == null && unknownValue == null) {
      throw ArgumentError('`$source` is not one of the supported values: '
          '${enumValues.values.join(', ')}');
    }
    return value ?? unknownValue;
  }

  final String id;

  // changeable
  bool exercise;
  String room;
  DateTime startTime;
  DateTime endTime;
  Repetition repetition;
  List<TimetableOccurrence> timetableOccurrences;
  bool isDeleted;
  bool reminder;

  Map<String, dynamic> toMap() => {
        'id': id,
        'exercise': exercise,
        'room': room,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'repetition': repetitionEnumMap[repetition],
        'timetableOccurrences':
            timetableOccurrences.map((e) => e.toMap()).toList(),
        'isDeleted': isDeleted,
        'reminder': reminder,
      };
}

enum Repetition { once, weekly, twoWeekly, fourWeekly }

const repetitionEnumMap = {
  Repetition.once: 0,
  Repetition.weekly: 1,
  Repetition.twoWeekly: 2,
  Repetition.fourWeekly: 3,
};
