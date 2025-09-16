import '../models/course.dart';
import '../models/question.dart';

abstract class Repository {
  // Courses
  Future<List<Course>> getCourses();
  Future<void> addCourse(Course c);
  Future<void> updateCourse(Course c);
  Future<void> deleteCourse(String id);

  // Questions
  Future<List<Question>> getQuestions(String courseId);
  Future<void> addQuestion(Question q);
  Future<void> updateQuestion(Question q);
  Future<void> deleteQuestion(String id);
}
