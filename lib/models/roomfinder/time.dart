class Time {
  DateTime start;
  DateTime end;

  Time(this.start, this.end);

  Time.fromJson(Map<String, dynamic> data){
    this.start = data["Start"];
    this.end = data["End"];
  }

  Map<String, dynamic> toMap() => {
    "Start" : start,
    "End" : end
  };
}