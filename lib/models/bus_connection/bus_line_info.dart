class BusLineInfo {
  final String station;
  final String arrival;
  final String departure;
  final String platform;

  BusLineInfo(this.station, this.arrival, this.departure, this.platform);

  @override
  String toString() => '(station: $station, arrival: $arrival, '
      'departure: $departure, platform: $platform)';

  factory BusLineInfo.fromJson(Map<String, dynamic> json) => BusLineInfo(
        json['station'],
        json['arrival'],
        json['departure'],
        json['platform'],
      );
}
