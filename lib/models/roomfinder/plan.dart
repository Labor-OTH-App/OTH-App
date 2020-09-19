class Plan {
  int floor;
  String url;

  Plan(this.floor, this.url);

  Plan.fromJson(Map<String, dynamic> data) {
    this.floor = data["floor"];
    this.url = data["url"];
  }

  toMap() => {
    "floor" : this.floor,
    "url" : this.url,
  };
}