class Episode {
  int? id;
  String title;
  int durationMinutes;
  DateTime releaseDate;
  int podcastId;
  List<int> guestIds;

  Episode({
    this.id,
    required this.title,
    required this.durationMinutes,
    required this.releaseDate,
    required this.podcastId,
    required this.guestIds,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'duration_minutes': durationMinutes,
      'release_date': releaseDate.toIso8601String().split('T')[0],
      'podcast_id': podcastId,
    };
  }

  factory Episode.fromMap(Map<String, dynamic> map) {
    return Episode(
      id: map['id'] as int?,
      title: map['title'] as String,
      durationMinutes: map['duration_minutes'] as int,
      releaseDate: DateTime.parse(map['release_date'] as String),
      podcastId: map['podcast_id'] as int,
      guestIds: [],
    );
  }

  @override
  String toString() => 'ID: ${id ?? "?"} | $title | ${durationMinutes}мин';
}