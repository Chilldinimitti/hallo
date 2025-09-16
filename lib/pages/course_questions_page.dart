import 'package:flutter/material.dart';
import '../data/repository.dart';
import '../models/course.dart';
import '../models/question.dart';
import '../services/ai_service.dart';
import 'quiz_page.dart';

class CourseQuestionsPage extends StatefulWidget {
  final Repository repo;
  final Course course;
  const CourseQuestionsPage({super.key, required this.repo, required this.course});

  @override
  State<CourseQuestionsPage> createState() => _CourseQuestionsPageState();
}

class _CourseQuestionsPageState extends State<CourseQuestionsPage> {
  bool _busy = false;

  Future<void> _editCourse() async {
    final c = widget.course;
    final titleC = TextEditingController(text: c.title);
    final levelC = TextEditingController(text: c.level);
    final lessonsC = TextEditingController(text: c.lessons.toString());
    final descC = TextEditingController(text: c.description);
    final form = GlobalKey<FormState>();

    final updated = await showDialog<Course>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kurs bearbeiten'),
        content: Form(
          key: form,
          child: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: titleC, decoration: const InputDecoration(labelText: 'Titel'), validator: (v)=> v==null||v.isEmpty?'Pflichtfeld':null),
              TextFormField(controller: levelC, decoration: const InputDecoration(labelText: 'Level')),
              TextFormField(controller: lessonsC, decoration: const InputDecoration(labelText: 'Lektionen'), keyboardType: TextInputType.number, validator: (v)=> int.tryParse(v??'')==null?'Zahl':null),
              TextFormField(controller: descC, decoration: const InputDecoration(labelText: 'Beschreibung')),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: ()=> Navigator.pop(ctx), child: const Text('Abbrechen')),
          FilledButton(onPressed: (){
            if(form.currentState!.validate()){
              Navigator.pop(ctx, Course(id: c.id, title: titleC.text, level: levelC.text, lessons: int.parse(lessonsC.text), description: descC.text));
            }
          }, child: const Text('Speichern')),
        ],
      ),
    );

    if (updated != null) {
      await widget.repo.updateCourse(updated);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kurs gespeichert')));
      setState(() {});
    }
  }

  Future<void> _editQuestion({Question? q}) async {
    final textC = TextEditingController(text: q?.text ?? '');
    final a0 = TextEditingController(text: q?.answers.elementAtOrNull(0) ?? '');
    final a1 = TextEditingController(text: q?.answers.elementAtOrNull(1) ?? '');
    final a2 = TextEditingController(text: q?.answers.elementAtOrNull(2) ?? '');
    final a3 = TextEditingController(text: q?.answers.elementAtOrNull(3) ?? '');
    int correct = q?.correct ?? 0;
    final form = GlobalKey<FormState>();

    final res = await showDialog<Question>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(q == null ? 'Frage hinzufügen' : 'Frage bearbeiten'),
          content: Form(
            key: form,
            child: SizedBox(
              width: 480,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: textC, decoration: const InputDecoration(labelText: 'Fragetext'), validator: (v)=> v==null||v.isEmpty?'Pflichtfeld':null),
                const SizedBox(height: 8),
                for (int i=0; i<4; i++)
                  Row(children: [
                    Radio<int>(value: i, groupValue: correct, onChanged: (v){ setDlg(()=> correct = v!); }),
                    Expanded(child: TextFormField(
                      controller: [a0,a1,a2,a3][i],
                      decoration: InputDecoration(labelText: 'Antwort ${i+1} (richtige markieren)'),
                      validator: (v)=> v==null||v.isEmpty?'Pflichtfeld':null,
                    )),
                  ]),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: ()=> Navigator.pop(ctx), child: const Text('Abbrechen')),
            FilledButton(onPressed: (){
              if(form.currentState!.validate()){
                Navigator.pop(ctx, Question(
                  id: q?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  courseId: widget.course.id,
                  text: textC.text,
                  answers: [a0.text, a1.text, a2.text, a3.text],
                  correct: correct,
                ));
              }
            }, child: const Text('Speichern')),
          ],
        ),
      ),
    );

    if (res != null) {
      if (q == null) {
        await widget.repo.addQuestion(res);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Frage hinzugefügt')));
      } else {
        await widget.repo.updateQuestion(res);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Frage gespeichert')));
      }
      setState(() {});
    }
  }

  Future<void> _generateAiQuestion() async {
    setState(() => _busy = true);
    try {
      final ai = AiService(); // Key ist im Service fest hinterlegt
      final q = await ai.generateQuestion(
        courseId: widget.course.id,
        courseTitle: widget.course.title,
      );
      await widget.repo.addQuestion(q);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AI-Frage erstellt')));
      setState(() {}); // Liste neu laden
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI-Fehler: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    return Scaffold(
      appBar: AppBar(
        title: Text('Fragen – ${c.title}'),
        actions: [
          IconButton(onPressed: _busy ? null : _editCourse, icon: const Icon(Icons.edit)),
          const SizedBox(width: 4),
          FilledButton.icon(onPressed: _busy ? null : ()=> _editQuestion(), icon: const Icon(Icons.add), label: const Text('Frage')),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _generateAiQuestion,
            icon: _busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
            label: const Text('AI Frage'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () async {
              final qs = await widget.repo.getQuestions(c.id);
              if (!context.mounted) return;
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => QuizPage(questions: qs)));
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Quiz starten'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<Question>>(
        future: widget.repo.getQuestions(c.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final qs = snap.data!;
          if (qs.isEmpty) return const Center(child: Text('Noch keine Fragen. Füge welche hinzu.'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: qs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final q = qs[i];
              return ListTile(
                leading: const Icon(Icons.help_outline),
                title: Text(q.text),
                subtitle: Text('Antworten: ${q.answers.length} • Richtig: ${q.correct+1}'),
                onTap: ()=> _editQuestion(q: q),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await widget.repo.deleteQuestion(q.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Frage gelöscht')));
                    }
                    setState(() {});
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

extension<E> on List<E> {
  E? elementAtOrNull(int i) => (i >= 0 && i < length) ? this[i] : null;
}
