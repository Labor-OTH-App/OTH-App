class JobItemDetails {
  JobItemDetails({
    this.id,
    this.title,
    this.text,
    this.logo,
    this.company,
    this.industries,
    this.url,
    this.websiteUrl,
    this.creationDate,
    this.expiryDate,
    this.faculties,
    this.lat,
    this.lng,
    this.country,
    this.contactTitle,
    this.contactForename,
    this.contactSurname,
    this.contactEmail,
  });

  factory JobItemDetails.fromJson(Map<String, dynamic> data) => JobItemDetails(
        id: data['id'],
        title: data['title'],
        text: data['text'],
        logo: data['logo'],
        company: data['company'],
        industries: List<int>.from(data['industries']),
        url: data['url'],
        websiteUrl: data['websiteUrl'],
        creationDate: DateTime.parse(data['creationDate']),
        expiryDate: DateTime.parse(data['expiryDate']),
        faculties: List<String>.from(data['faculties']),
        lat: data['lat'],
        lng: data['lng'],
        country: data['country'],
        contactTitle: data['contactTitle'],
        contactForename: data['contactForname'],
        contactSurname: data['contactSurname'],
        contactEmail: data['contactEmail'],
      );

  // General
  final int id;
  final String title;
  final String text;
  final String logo;
  final String company;
  final List<int> industries;

  // Website
  final String url;
  final String websiteUrl;

  // Dates
  final DateTime creationDate;
  final DateTime expiryDate;

  final List<String> faculties;

  // Location
  final double lat;
  final double lng;
  final String country;

  // Contact
  final String contactTitle;
  final String contactForename;
  final String contactSurname;
  final String contactEmail;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'text': text,
        'logo': logo,
        'company': company,
        'industries': industries,
        'url': url,
        'websiteUrl': websiteUrl,
        'creationDate': creationDate.toString(),
        'expiryDate': expiryDate.toString(),
        'faculties': faculties,
        'lat': lat,
        'lng': lng,
        'country': country,
        'contactTitle': contactTitle,
        'contactForename': contactForename,
        'contactSurname': contactSurname,
        'contactEmail': contactEmail,
      };
}
