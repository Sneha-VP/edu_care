class Feed {
  final int id;
  final String thumbnail;
  final String videoUrl;
  final String desc;
  final String username;

  Feed({
    required this.id,
    required this.thumbnail,
    required this.videoUrl,
    required this.desc,
    required this.username,
  });

  factory Feed.fromJson(Map<String,dynamic> json){
    return Feed(
      id: json['id'] ?? 0,
      thumbnail: json['image'] ?? '',        // match API key
      videoUrl: json['video'] ?? '',
      desc: json['description'] ?? '',
      username: json['user'] != null ? (json['user']['name'] ?? '') : '',
    );
  }
}
