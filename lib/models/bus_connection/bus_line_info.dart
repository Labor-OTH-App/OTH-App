class BusLineInfo {
  BusLineInfo(this.station, this.arrival, this.departure, this.platform);

  factory BusLineInfo.fromJson(Map<String, dynamic> json) => BusLineInfo(
        json['station'],
        json['arrival'],
        json['departure'],
        json['platform'],
      );

  final String station;
  final String arrival;
  final String departure;
  final String platform;

  @override
  String toString() => '(station: $station, arrival: $arrival, '
      'departure: $departure, platform: $platform)';
}
