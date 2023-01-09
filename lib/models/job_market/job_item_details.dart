class JobItemDetails {
  // General
  int id;
  String title;
  String text;
  String logo;
  String company;
  List<int> industries;

  // Website
  String url;
  String websiteUrl;

  // Dates
  DateTime creationDate;
  DateTime expiryDate;

  List<String> faculties;

  // Location
  double lat;
  double lng;
  String country;

  // Contact
  String contactTitle;
  String contactForename;
  String contactSurname;
  String contactEmail;

  JobItemDetails(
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
      this.contactEmail);

  JobItemDetails.fromJson(Map<String, dynamic> data) {
    id = data['id'];
    title = data['title'];
    text = data['text'];
    logo = data['logo'];
    company = data['company'];
    industries = data['industries'].toList().cast<int>();
    url = data['url'];
    websiteUrl = data['websiteUrl'];
    creationDate = DateTime.parse(data['creationDate']);
    expiryDate = DateTime.parse(data['expiryDate']);
    faculties = data['faculties'].toList().cast<String>();
    lat = data['lat'];
    lng = data['lng'];
    country = data['country'];
    contactTitle = data['contactTitle'];
    contactForename = data['contactForname'];
    contactSurname = data['contactSurname'];
    contactEmail = data['contactEmail'];
  }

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
