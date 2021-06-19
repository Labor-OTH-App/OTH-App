class Plan {
  int floor;
  String url;

  Plan(this.floor, this.url);

  Plan.fromJson(Map<String, dynamic> data) {
    this.floor = data["floor"];
    this.url = data["plan"];
  }

  toMap() => {
        "floor": this.floor,
        "plan": this.url,
      };
}
