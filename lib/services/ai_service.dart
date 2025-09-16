import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';

class AiService {
  final String apiKey;
  AiService() : apiKey = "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";

  Future<Question> generateQuestion({
    required String courseId,
    required String courseTitle,
  }) async {
    const endpoint = 'https://openrouter.ai/api/v1/chat/completions';

    final req = {
      "model": "nvidia/nemotron-nano-9b-v2:free",
      "messages": [
        {
          "role": "system",
          "content":
              "Du erzeugst Multiple-Choice-Fragen als reines JSON. "
              "Schema: {\"text\": string, \"answers\": [string,string,string,string], \"correct\": int(0-3)}. "
              "Die Frage muss fachlich plausibel sein und genau 4 Antworten haben."
        },
        {
          "role": "user",
          "content":
              "Erstelle EINE Multiple-Choice-Frage (deutsch) zum Kursthema: \"$courseTitle\". "
              "Achte darauf, dass nur eine Antwort korrekt ist. Liefere ausschließlich JSON im beschriebenen Schema."
        }
      ],
      "temperature": 0.2
    };

    final resp = await http.post(
      Uri.parse(endpoint),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(req),
    );

    if (resp.statusCode != 200) {
      throw Exception('OpenRouter ${resp.statusCode}: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final content = (data["choices"]?[0]?["message"]?["content"] ?? "").toString().trim();

    final cleaned = content
        .replaceAll(RegExp(r'```json', multiLine: true), '')
        .replaceAll('```', '')
        .trim();

    final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
    final answers = (parsed["answers"] as List).map((e) => e.toString()).toList();
    final correct = (parsed["correct"] as num).toInt();

    if (answers.length != 4 || correct < 0 || correct > 3) {
      throw Exception('Ungültiges AI-Format: $cleaned');
    }

    return Question(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      courseId: courseId,
      text: parsed["text"].toString(),
      answers: answers,
      correct: correct,
    );
  }
}
