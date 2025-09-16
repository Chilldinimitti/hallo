import 'package:flutter/material.dart';
import '../models/course.dart';

class CourseTile extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
  const CourseTile({super.key, required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.menu_book_outlined),
      title: Text(course.title),
      subtitle: Text('${course.level} • ${course.lessons} Lektionen'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
