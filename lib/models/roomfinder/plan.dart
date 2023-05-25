class Plan {
  Plan({
    this.floor,
    this.url,
  });

  factory Plan.fromJson(Map<String, dynamic> data) => Plan(
        floor: data['floor'] ?? '',
        url: data['plan'] ?? '',
      );

  final int floor;
  final String url;

  Map<String, dynamic> toMap() => {
        'floor': floor,
        'plan': url,
      };
}
