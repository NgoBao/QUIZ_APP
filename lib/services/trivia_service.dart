import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/question.dart';

class TriviaService {
  Future<List<Question>> fetchQuestions() async {
    const apiKey = String.fromEnvironment('QUIZ_API_KEY');

    if (apiKey.isEmpty) {
      throw Exception(
        'Missing API key. Run with --dart-define=QUIZ_API_KEY=YOUR_API_KEY',
      );
    }

    final uri = Uri.parse(
      'https://quizapi.io/api/v1/questions?limit=10&offset=0&category=Programming&difficulty=EASY&type=MULTIPLE_CHOICE&random=true',
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
    ).timeout(const Duration(seconds: 10));

    print('Bearer status: ${response.statusCode}');
    print('Bearer body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load questions. Status: ${response.statusCode}\nBody: ${response.body}',
      );
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected API format.');
    }

    if (decoded['success'] != true || decoded['data'] is! List) {
      throw Exception('API returned invalid success/data structure.');
    }

    final rawQuestions = decoded['data'] as List<dynamic>;

    final questions = rawQuestions
        .whereType<Map<String, dynamic>>()
        .map((item) => Question.fromJson(item))
        .where((q) => q.question.isNotEmpty)
        .where((q) => q.options.isNotEmpty)
        .where((q) => q.correctAnswer.isNotEmpty)
        .toList();

    print('Parsed valid questions: ${questions.length}');

    if (questions.isEmpty) {
      throw Exception('Questions loaded, but none could be parsed correctly.');
    }

    return questions;
  }
}