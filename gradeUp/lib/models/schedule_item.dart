/// One recurring weekly class slot from `GET /api/schedule/`.
class ScheduleItem {
  final int? id;
  final int dayOfWeek; // 1 = Monday .. 7 = Sunday (matches DateTime.weekday)
  final String day; // short label from the server, e.g. "Mon"
  final String course;
  final String time; // display label, e.g. "9:00 AM"
  final String location;

  ScheduleItem({
    this.id,
    required this.dayOfWeek,
    required this.day,
    required this.course,
    required this.time,
    this.location = '',
  });

  bool get isToday => dayOfWeek == DateTime.now().weekday;

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: (json['id'] as num?)?.toInt(),
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      day: json['day'] ?? '',
      course: json['course'] ?? '',
      time: json['time'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'dayOfWeek': dayOfWeek,
        'course': course,
        'time': time,
        'location': location,
      };
}
