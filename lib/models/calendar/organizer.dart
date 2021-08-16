class Organizer {
  static const EMAIL_NULL_VALUE = "keine Email-Adresse angegeben";
  String name;
  String email;
  String description;

  Organizer(this.name, this.email, this.description);

  Organizer.fromJson(Map<String, dynamic> data) {
    this.name = data['name'] ?? 'kein Name angegeben';
    this.email = data['email'] == null || data['email'] == ""
        ? EMAIL_NULL_VALUE
        : data['email'];
    this.description = data['description'] ?? 'keine Beschreibung';
  }

  Organizer.fallback() {
    name = "kein Name angegeben";
    email = EMAIL_NULL_VALUE;
    description = "keine Beschreibung verfügbar";
  }

  String toJsonString() {
    return '{ "name" : "$name", "email" : "$email", "description" : "$description"}';
  }

  @override
  String toString() {
    return 'Organizer{name: $name, email: $email, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['name'] = name;
    map['email'] = email;
    map['description'] = description;
    return map;
  }
}
