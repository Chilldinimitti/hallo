import 'package:flutter/material.dart';
import '../models/question.dart';

class QuizPage extends StatefulWidget {
  final List<Question> questions;
  const QuizPage({super.key, required this.questions});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int current = 0;
  int score = 0;

  void _answer(int idx) {
    if (widget.questions.isEmpty) return;
    final q = widget.questions[current];
    final good = idx == q.correct;
    if (good) score++;
    final isLast = current == widget.questions.length - 1;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(good ? 'Richtig' : 'Falsch'),
        content: Text('Richtige Antwort: ${q.answers[q.correct]}'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Weiter'))],
      ),
    ).then((_) {
      if (!mounted) return;
      if (isLast) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Fertig!'),
            content: Text('Dein Score: $score / ${widget.questions.length}'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
          ),
        ).then((_) {
          // zurück zur Kursübersicht: Quiz poppen, dann evtl. die Fragen-Seite
          Navigator.of(context).pop();           // pop Quiz
          Future.microtask(() => Navigator.of(context).maybePop()); // pop Fragen-Seite → Kurse
        });
      } else {
        setState(() => current++);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const Scaffold(body: Center(child: Text('Keine Fragen vorhanden.')));
    }
    final q = widget.questions[current];
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Frage ${current + 1}/${widget.questions.length}', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(q.text, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...List.generate(q.answers.length, (i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: FilledButton.tonal(
                      onPressed: () => _answer(i),
                      child: Align(alignment: Alignment.centerLeft, child: Text(q.answers[i])),
                    ),
                  )),
              const Spacer(),
              Text('Score: $score', style: Theme.of(context).textTheme.titleMedium),
            ]),
          ),
        ),
      ),
    );
  }
}
