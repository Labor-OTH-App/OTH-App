class BusLine {
  final DateTime departure;
  final int delay;
  final String line;
  final String to;
  BusLineData data;

  BusLine(this.departure, this.delay, this.line, this.to, [this.data]);

  @override
  String toString() {
    return '(departure: $departure, delay: $delay, line: $line, to: $to)';
  }

  factory BusLine.fromJson(Map<String, dynamic> json) {
    return BusLine(json['departure'], json['delay'], json['line'], json['to'], json['data']);
  }
}

class BusLineData {
  final String line;
  final String stop;
  final String tripCode;
  final String date;
  final String time;

  BusLineData(this.line, this.stop, this.tripCode, this.date, this.time);

  @override
  String toString() {
    return '(line: $line, stop: $stop, tripCode: $tripCode, date: $date, time: $time)';
  }

  factory BusLineData.fromJson(Map<String, dynamic> json) {
    return BusLineData(
      json['line'],
      json['stop'],
      json['tripCode'],
      json['date'],
      json['time'],
    );
  }
}
