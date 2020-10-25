class OpeningDate {
  final String date;
  final bool closed;

  OpeningDate(this.date, this.closed);

  factory OpeningDate.fromJson(Map<String, dynamic> json) {
    return new OpeningDate(json['date'], json['closed']);
  }
}