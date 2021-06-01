class BusLine {
  final DateTime departure;
  final int delay;
  final String line;
  final String to;

  BusLine(this.departure, this.delay, this.line, this.to);

  @override
  String toString() {
    return "(departure: $departure, delay: $delay, line: $line, to: $to)";
  }
  factory BusLine.fromJson(Map<String, dynamic> json) {
    return BusLine(
        json['departure'],
        json['delay'],
        json['line'],
        json['to']
    );
  }
}