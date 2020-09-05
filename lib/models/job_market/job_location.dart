class JobLocation {
  double lat;
  double lng;
  int radius;

  JobLocation(this.lat, this.lng, this.radius);

  JobLocation.fromJson(Map<String, dynamic> data){
    this.lat = data["lat"];
    this.lng = data["lng"];
    this.radius = data["radius"];
  }

  Map<String, dynamic> toMap() => {
    "lat" : lat,
    "lng" : lng,
    "radius" : radius
  };
}
