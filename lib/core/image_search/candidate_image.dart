class CandidateImage {
  final String title;
  final String thumbnailUrl;
  final String originalUrl;
  final String source;

  const CandidateImage({
    required this.title,
    required this.thumbnailUrl,
    required this.originalUrl,
    required this.source,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'originalUrl': originalUrl,
      'source': source,
    };
  }

  factory CandidateImage.fromJson(Map<String, dynamic> json) {
    return CandidateImage(
      title: json['title'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      originalUrl: json['originalUrl'] as String? ?? '',
      source: json['source'] as String? ?? 'Online',
    );
  }
}
