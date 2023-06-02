class JobLocation {
  JobLocation({
    this.lat,
    this.lng,
    this.radius,
  });

  factory JobLocation.fromJson(Map<String, dynamic> data) => JobLocation(
        lat: data['lat'],
        lng: data['lng'],
        radius: data['radius'],
      );

  final double lat;
  final double lng;
  final int radius;

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'radius': radius};
}
