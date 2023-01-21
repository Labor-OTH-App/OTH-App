class Plan {
  Plan(this.floor, this.url);

  Plan.fromJson(Map<String, dynamic> data) {
    floor = data['floor'];
    url = data['plan'];
  }

  int floor;
  String url;

  Object toMap() => {
        'floor': floor,
        'plan': url,
      };
}
