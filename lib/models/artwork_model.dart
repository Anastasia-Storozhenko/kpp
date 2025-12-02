class Artwork {
  final String id;
  final String title;
  final String? artist;
  final String? description;
  final String? imageUrl;
  final String? date;

  Artwork({
    required this.id,
    required this.title,
    this.artist,
    this.description,
    this.imageUrl,
    this.date,
  });

  factory Artwork.fromJson(Map<String, dynamic> json) {
    return Artwork(
      id: json['id'].toString(),
      title: json['title'] ?? 'Untitled',
      artist: json['artist_display'] ?? 'Unknown',
      description: json['description'] ?? json['medium_display'],
      imageUrl: json['image_id'] != null
          ? 'https://www.artic.edu/iiif/2/${json['image_id']}/full/843,/0/default.jpg'
          : null,
      date: json['date_display'],
    );
  }
}