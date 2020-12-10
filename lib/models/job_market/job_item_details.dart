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
    this.id = data["id"];
    this.title = data["title"];
    this.text = data["text"];
    this.logo = data["logo"];
    this.company = data["company"];
    this.industries = data["industries"].toList().cast<int>();
    this.url = data["url"];
    this.websiteUrl = data["websiteUrl"];
    this.creationDate = DateTime.parse(data["creationDate"]);
    this.expiryDate = DateTime.parse(data["expiryDate"]);
    this.faculties = data["faculties"].toList().cast<String>();
    this.lat = data["lat"];
    this.lng = data["lng"];
    this.country = data["country"];
    this.contactTitle = data["contactTitle"];
    this.contactForename = data["contactForname"];
    this.contactSurname = data["contactSurname"];
    this.contactEmail = data["contactEmail"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "text": text,
        "logo": logo,
        "company": company,
        "industries": industries,
        "url": url,
        "websiteUrl": websiteUrl,
        "creationDate": creationDate.toString(),
        "expiryDate": expiryDate.toString(),
        "faculties": faculties,
        "lat": lat,
        "lng": lng,
        "country": country,
        "contactTitle": contactTitle,
        "contactForename": contactForename,
        "contactSurname": contactSurname,
        "contactEmail": contactEmail,
      };
}
