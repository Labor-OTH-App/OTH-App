class Occurrence {
  String id;
  bool exercise;
  String room;
  DateTime startTime;
  DateTime endTime;
  Repetition repetition;
  String occurrenceNote;

  Occurrence({this. id, this.exercise, this.room, this.startTime, this.endTime, this.repetition, this.occurrenceNote});
  Occurrence.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.exercise = data["exercise"];
    this.room = data["room"];
    this.startTime = DateTime.parse(data["startTime"]);
    this.endTime = DateTime.parse(data["endTime"]);
    this.repetition = _enumDecode(RepetitionEnumMap, data["repetition"]);
    this.occurrenceNote = data["occurrenceNote"];
  }

  Map<String, dynamic> toMap() => {
    "id": id,
    "exercise" : exercise,
    "room" : room,
    "startTime" : startTime.toIso8601String(),
    "endTime" : endTime.toIso8601String(),
    "repetition" : RepetitionEnumMap[repetition],
    "occurrenceNote" : occurrenceNote,
  };

  static T _enumDecode<T>(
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

enum Repetition {
  once, weekly, twoWeekly, monthly
}

const RepetitionEnumMap = {
  Repetition.once: 0,
  Repetition.weekly: 1,
  Repetition.twoWeekly: 2,
  Repetition.monthly: 3,
};