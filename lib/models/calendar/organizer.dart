class Organizer {
  Organizer({this.name, this.email, this.description});

  factory Organizer.fromJson(Map<String, dynamic> data) => Organizer(
        name: data['name'] ?? 'kein Name angegeben',
        email: data['email'] == null || data['email'] == ''
            ? emailNullValue
            : data['email'],
        description: data['description'] ?? 'keine Beschreibung',
      );

  factory Organizer.fallback() => Organizer(
        name: 'kein Name angegeben',
        email: emailNullValue,
        description: 'keine Beschreibung verfügbar',
      );

  static const emailNullValue = 'keine Email-Adresse angegeben';

  final String name;
  final String email;

  // changeable
  String description;

  String toJsonString() =>
      '{ "name" : "$name", "email" : "$email", "description" : "$description"}';

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
    map['name'] = name;
    map['email'] = email;
    map['description'] = description;
    return map;
  }

  @override
  String toString() =>
      'Organizer{name: $name, email: $email, description: $description}';
}
