class Resource {
  final int? id;
  final String title;
  final String description;
  final String type;
  final String subject;
  final String url;
  final bool isBookmarked;
  final bool isDownloaded;
  final DateTime? lastOpenedAt;

  Resource({
    this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.subject,
    required this.url,
    this.isBookmarked = false,
    this.isDownloaded = false,
    this.lastOpenedAt,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      subject: json['subject'] ?? '',
      url: json['url'] ?? '#',
      isBookmarked: json['isBookmarked'] ?? false,
      isDownloaded: json['isDownloaded'] ?? false,
      lastOpenedAt: json['lastOpenedAt'] != null
          ? DateTime.parse(json['lastOpenedAt']).toLocal()
          : null,
    );
  }

  /// Body for a create/update request. The server assigns [id], so it is omitted.
  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'type': type,
        'subject': subject,
        'url': url,
      };
}
