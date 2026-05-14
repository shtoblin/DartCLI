class Podcast {
  int? id;
  String title;
  String description;
  String category;
  int hostId;

  Podcast({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.hostId,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'host_id': hostId,
    };
  }

  factory Podcast.fromMap(Map<String, dynamic> map) {
    return Podcast(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      hostId: map['host_id'] as int,
    );
  }

  @override
  String toString() => 'ID: ${id ?? "?"} | $title | $category';
}