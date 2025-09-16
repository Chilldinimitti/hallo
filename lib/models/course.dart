class Course {
  final String id;
  final String title;
  final String level;
  final int lessons;
  final String description;

  Course({
    required this.id,
    required this.title,
    required this.level,
    required this.lessons,
    required this.description,
  });

  factory Course.fromMap(Map<String, dynamic> m) => Course(
        id: m['id'] as String,
        title: m['title'] as String,
        level: m['level'] as String,
        lessons: (m['lessons'] as num).toInt(),
        description: m['description'] as String,
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'level': level,
        'lessons': lessons,
        'description': description,
      };
}
