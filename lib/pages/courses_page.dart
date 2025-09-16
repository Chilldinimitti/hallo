import 'package:flutter/material.dart';
import '../data/repository.dart';
import '../models/course.dart';
import 'course_questions_page.dart';

class CoursesPage extends StatefulWidget {
  final Repository repo;
  final ValueChanged<Course> onOpen; // bleibt im Konstruktor, wird aber NICHT benutzt
  const CoursesPage({super.key, required this.repo, required this.onOpen});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  String query = '';

  Future<Course?> _courseDialog({Course? initial}) async {
    final id = initial?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final titleC = TextEditingController(text: initial?.title ?? '');
    final levelC = TextEditingController(text: initial?.level ?? 'Beginner');
    final lessonsC =
        TextEditingController(text: (initial?.lessons ?? 5).toString());
    final descC = TextEditingController(text: initial?.description ?? '');
    final form = GlobalKey<FormState>();

    return showDialog<Course>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(initial == null ? 'Kurs erstellen' : 'Kurs bearbeiten'),
        content: Form(
          key: form,
          child: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleC,
                  decoration: const InputDecoration(labelText: 'Titel'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Pflichtfeld' : null,
                ),
                TextFormField(
                  controller: levelC,
                  decoration: const InputDecoration(labelText: 'Level'),
                ),
                TextFormField(
                  controller: lessonsC,
                  decoration: const InputDecoration(labelText: 'Lektionen'),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      int.tryParse(v ?? '') == null ? 'Zahl' : null,
                ),
                TextFormField(
                  controller: descC,
                  decoration: const InputDecoration(labelText: 'Beschreibung'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(
                  ctx,
                  Course(
                    id: id,
                    title: titleC.text.trim(),
                    level: levelC.text.trim(),
                    lessons: int.parse(lessonsC.text.trim()),
                    description: descC.text.trim(),
                  ),
                );
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCourse() async {
    final c = await _courseDialog();
    if (c == null) return;
    await widget.repo.addCourse(c);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kurs „${c.title}“ erstellt')),
    );
  }

  Future<void> _editCourse(Course c) async {
    final updated = await _courseDialog(initial: c);
    if (updated == null) return;
    await widget.repo.updateCourse(updated);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kurs gespeichert')),
    );
  }

  Future<void> _deleteCourse(Course c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kurs löschen?'),
        content: Text('„${c.title}“ und alle dazugehörigen Fragen werden gelöscht. Fortfahren?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          FilledButton.tonal(onPressed: () => Navigator.pop(ctx, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (ok != true) return;

    await widget.repo.deleteCourse(c.id);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kurs „${c.title}“ gelöscht')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toolbar
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Suche nach Titel/Level',
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _addCourse,
                icon: const Icon(Icons.add),
                label: const Text('Neu'),
              ),
            ],
          ),
        ),

        // Liste
        Expanded(
          child: FutureBuilder<List<Course>>(
            future: widget.repo.getCourses(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final list = snap.data!
                  .where((c) =>
                      c.title.toLowerCase().contains(query.toLowerCase()) ||
                      c.level.toLowerCase().contains(query.toLowerCase()))
                  .toList();

              if (list.isEmpty) {
                return const Center(child: Text('Keine Kurse gefunden'));
              }

              return ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final c = list[i];

                  return ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(c.title),
                    subtitle: Text('${c.level} • ${c.lessons} Lektionen'),
                    onTap: () {
                      // WICHTIG: kein Side-Panel mehr triggern
                      Navigator.of(context)
                          .push(MaterialPageRoute(
                            builder: (_) => CourseQuestionsPage(
                              repo: widget.repo,
                              course: c,
                            ),
                          ))
                          .then((_) => setState(() {})); // Liste auffrischen
                    },
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          tooltip: 'Bearbeiten',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _editCourse(c),
                        ),
                        IconButton(
                          tooltip: 'Löschen',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteCourse(c),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Mehr',
                          onSelected: (value) {
                            switch (value) {
                              case 'edit':
                                _editCourse(c);
                                break;
                              case 'delete':
                                _deleteCourse(c);
                                break;
                            }
                          },
                          itemBuilder: (ctx) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Bearbeiten'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(Icons.delete_outline),
                                title: Text('Löschen'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
