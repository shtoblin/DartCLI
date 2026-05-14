class Guest {
  int? id;
  String name;
  String profession;
  String contactInfo;

  Guest({
    this.id,
    required this.name,
    required this.profession,
    required this.contactInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'profession': profession,
      'contact_info': contactInfo,
    };
  }

  factory Guest.fromMap(Map<String, dynamic> map) {
    return Guest(
      id: map['id'] as int?,
      name: map['name'] as String,
      profession: map['profession'] as String,
      contactInfo: map['contact_info'] as String,
    );
  }

  @override
  String toString() => 'ID: ${id ?? "?"} | $name | $profession';
}