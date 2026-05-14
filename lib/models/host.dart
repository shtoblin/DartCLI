class Host {
  int? id;
  String name;
  String email;
  String bio;

  Host({this.id, required this.name, required this.email, required this.bio});

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'bio': bio,
    };
  }

  factory Host.fromMap(Map<String, dynamic> map) {
    return Host(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      bio: map['bio'] as String,
    );
  }

  @override
  String toString() => 'ID: ${id ?? "?"} | $name | $email';
}