import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class Occurrence {
  String id;
  bool exercise;
  String room;
  DateTime startTime;
  DateTime endTime;
  Repetition repetition;
  List<TimetableOccurrence> timetableOccurrences;
  bool isDeleted;
  bool reminder;

  Occurrence(
      {this.id,
      this.exercise,
      this.room,
      this.startTime,
      this.endTime,
      this.repetition,
      this.timetableOccurrences,
      this.isDeleted,
      this.reminder});

  Occurrence.fromJson(Map<String, dynamic> data) {
    id = data['id'];
    exercise = data['exercise'];
    room = data['room'];
    startTime = DateTime.parse(data['startTime']);
    endTime = DateTime.parse(data['endTime']);
    repetition = enumDecode(repetitionEnumMap, data['repetition']);
    timetableOccurrences = List<dynamic>.of(data['timetableOccurrences'])
        .map<TimetableOccurrence>(
            (event) => TimetableOccurrence.fromJson(event))
        .toList();
    isDeleted = data['isDeleted'];
    reminder = data['reminder'];
  }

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

  static T enumDecode<T>(
    Map<T, dynamic> enumValues,
    dynamic source, {
    T unknownValue,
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
}

enum Repetition { once, weekly, twoWeekly, fourWeekly }

const repetitionEnumMap = {
  Repetition.once: 0,
  Repetition.weekly: 1,
  Repetition.twoWeekly: 2,
  Repetition.fourWeekly: 3,
};
