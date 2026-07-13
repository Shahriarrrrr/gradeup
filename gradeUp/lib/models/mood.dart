class MoodEntry {
  final int? id;
  final DateTime timestamp;
  final String mood; // 'excellent' | 'good' | 'okay' | 'bad'
  final String? notes;
  final List<String> tags; // for extra labels like "exam", "stress"

  MoodEntry({
    this.id,
    required this.timestamp,
    required this.mood,
    this.notes,
    this.tags = const [],
  });

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      id: (json['id'] as num?)?.toInt(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp']).toLocal()
          : DateTime.now(),
      mood: json['mood'] ?? 'good',
      notes: json['notes'],
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toUtc().toIso8601String(),
        'mood': mood,
        'notes': notes,
        'tags': tags,
      };
}
