class Platform {
  int? id;
  String name;
  String url;
  int podcastId;

  Platform({
    this.id,
    required this.name,
    required this.url,
    required this.podcastId,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'url': url,
      'podcast_id': podcastId,
    };
  }

  factory Platform.fromMap(Map<String, dynamic> map) {
    return Platform(
      id: map['id'] as int?,
      name: map['name'] as String,
      url: map['url'] as String,
      podcastId: map['podcast_id'] as int,
    );
  }

  @override
  String toString() => 'ID: ${id ?? "?"} | $name | $url';
}