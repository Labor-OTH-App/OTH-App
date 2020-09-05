class JobLocation {
  double lat;
  double lng;
  int radius;

  JobLocation(this.lat, this.lng, this.radius);

  JobLocation.fromJson(Map<String, dynamic> data){
    this.lat = data["id"];
    this.lng = data["title"];
    this.radius = data["logo"];

  }

  Map<String, dynamic> toMap() => {
    "lat" : lat,
    "lng" : lng,
    "radius" : radius
  };
}
