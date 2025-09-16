import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course.dart';
import '../models/question.dart';
import 'repository.dart';

class FirestoreRepository implements Repository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _courses => _db.collection('courses');
  CollectionReference<Map<String, dynamic>> get _questions => _db.collection('questions');

  // Courses
  @override
  Future<List<Course>> getCourses() async {
    final snap = await _courses.orderBy('title').get();
    return snap.docs.map((d) => Course.fromMap({'id': d.id, ...d.data()})).toList();
  }

  @override
  Future<void> addCourse(Course c) => _courses.doc(c.id).set(c.toMap());

  @override
  Future<void> updateCourse(Course c) => _courses.doc(c.id).update(c.toMap());

  @override
  Future<void> deleteCourse(String id) async {
    final batch = _db.batch();
    batch.delete(_courses.doc(id));
    final qs = await _questions.where('courseId', isEqualTo: id).get();
    for (final d in qs.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  // Questions
  @override
  Future<List<Question>> getQuestions(String courseId) async {
    final snap = await _questions.where('courseId', isEqualTo: courseId).get();
    return snap.docs.map((d) => Question.fromMap({'id': d.id, ...d.data()})).toList();
  }

  @override
  Future<void> addQuestion(Question q) => _questions.doc(q.id).set(q.toMap());

  @override
  Future<void> updateQuestion(Question q) => _questions.doc(q.id).update(q.toMap());

  @override
  Future<void> deleteQuestion(String id) => _questions.doc(id).delete();

  // Seed-Daten (optional)
  Future<void> seedIfEmpty() async {
    final c = await _courses.limit(1).get();
    if (c.docs.isNotEmpty) return;

    final seedCourses = [
      Course(id: 'c1', title: 'UI Design Basics', level: 'Beginner', lessons: 8, description: 'Intro zu Farben, Layout und Navigation.'),
      Course(id: 'c2', title: 'Flutter Widgets', level: 'Intermediate', lessons: 10, description: 'Stateful/Stateless, Navigation, Forms.'),
      Course(id: 'c3', title: 'Database CRUD', level: 'Intermediate', lessons: 7, description: 'Repository Pattern & Persistenz.'),
    ];

    final batch = _db.batch();
    for (final c in seedCourses) {
      batch.set(_courses.doc(c.id), c.toMap());
    }

    batch.set(_questions.doc('q1'), Question(
      id: 'q1', courseId: 'c1',
      text: 'Welche Eigenschaft gehört NICHT zu den „Goldenen Regeln“?',
      answers: ['Capability', 'Usability', 'Profitability', 'Learnability'],
      correct: 2,
    ).toMap());

    batch.set(_questions.doc('q2'), Question(
      id: 'q2', courseId: 'c1',
      text: 'Was ist gutes Navigations-Feedback?',
      answers: ['Keine Hervorhebung', 'Aktiven Screen markieren', 'Versteckte Buttons', 'Zufällige Farben'],
      correct: 1,
    ).toMap());

    await batch.commit();
  }
}
