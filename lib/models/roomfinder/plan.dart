class Plan {
  int floor;
  String url;

  Plan(this.floor, this.url);

  Plan.fromJson(Map<String, dynamic> data) {
    floor = data['floor'] ?? '';
    url = data['plan'] ?? '';
  }

  toMap() => {
        'floor': floor,
        'plan': url,
      };
}
