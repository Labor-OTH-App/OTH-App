class BusLine {
  final DateTime departure;
  final String line;
  final String to;
  final String category;

  BusLine(this.departure, this.line, this.to, this.category);

  factory BusLine.fromJson(Map<String, dynamic> json) {
    return BusLine(
        json['departure'],
        json['line'],
        json['to'],
        json['category'],
    );
  }
}