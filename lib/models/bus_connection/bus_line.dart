class BusLine {
  BusLine(this.departure, this.delay, this.line, this.to, [this.data]);

  factory BusLine.fromJson(Map<String, dynamic> json) => BusLine(
        json['departure'],
        json['delay'],
        json['line'],
        json['to'],
        json['data'],
      );

  final DateTime departure;
  final int delay;
  final String line;
  final String to;
  final BusLineData data;

  @override
  String toString() =>
      '(departure: $departure, delay: $delay, line: $line, to: $to)';
}

class BusLineData {
  BusLineData(this.line, this.stop, this.tripCode, this.date, this.time);

  factory BusLineData.fromJson(Map<String, dynamic> json) => BusLineData(
        json['line'],
        json['stop'],
        json['tripCode'],
        json['date'],
        json['time'],
      );

  final String line;
  final String stop;
  final String tripCode;
  final String date;
  final String time;

  @override
  String toString() => '(line: $line, stop: $stop, tripCode: $tripCode, '
      'date: $date, time: $time)';
}
