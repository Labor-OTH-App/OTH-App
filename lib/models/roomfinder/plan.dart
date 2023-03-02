class Plan {
  Plan(this.floor, this.url);

  Plan.fromJson(Map<String, dynamic> data) {
    floor = data['floor'] ?? '';
    url = data['plan'] ?? '';
  }

  int floor;
  String url;

  Map<String, dynamic> toMap() => {
        'floor': floor,
        'plan': url,
      };
}
