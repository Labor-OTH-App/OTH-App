class JobItem {
  JobItem({
    this.id,
    this.title,
    this.logo,
    this.url,
    this.company,
    this.country,
    this.isFavorite,
    this.refreshDate,
  });

  factory JobItem.fromJson(Map<String, dynamic> data) {
    String decode(String input) =>
        input.replaceAll(RegExp(r'[^\x20-\x7E-ÄÖÜäöü]'), '');

    return JobItem(
      id: data['id'],
      title: decode(data['title']),
      logo: data['logo'],
      url: data['url'],
      company: decode(data['company']),
      country: data['country'],
      isFavorite: data['isFavorite'] ?? false,
      refreshDate: data['refreshDate'] == null
          ? null
          : DateTime.parse(data['refreshDate']),
    );
  }

  final int id;
  final String title;
  final String logo;
  final String url;
  final String company;
  final String country;
  final DateTime refreshDate;

  // changeable
  bool isFavorite = false;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'logo': logo,
        'url': url,
        'company': company,
        'country': country,
        'refreshDate': refreshDate?.toString(),
        'isFavorite': isFavorite ?? false,
      };
}
