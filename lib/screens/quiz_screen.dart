import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/question.dart';
import '../services/trivia_service.dart';
import '../widgets/answer_button.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final TriviaService _triviaService = TriviaService();

  List<Question> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedAnswer;
  bool _answered = false;
  List<String> _shuffledOptions = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentIndex = 0;
      _score = 0;
      _selectedAnswer = null;
      _answered = false;
      _questions = [];
      _shuffledOptions = [];
    });

    try {
      final questions = await _triviaService.fetchQuestions();
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
      _prepareOptions();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _prepareOptions() {
    if (_questions.isEmpty || _currentIndex >= _questions.length) return;

    final options = List<String>.from(_questions[_currentIndex].options);
    options.shuffle(Random());
    setState(() {
      _shuffledOptions = options;
      _selectedAnswer = null;
      _answered = false;
    });
  }

  void _selectAnswer(String answer) {
    if (_answered) return;

    final currentQuestion = _questions[_currentIndex];
    final bool isCorrect = answer == currentQuestion.correctAnswer;

    setState(() {
      _selectedAnswer = answer;
      _answered = true;
      if (isCorrect) {
        _score++;
      }
    });
  }

  void _goToNextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
      });
      _prepareOptions();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(score: _score, totalQuestions: _questions.length),
        ),
      );
    }
  }

  Color _getAnswerColor(String option) {
    if (!_answered) return Colors.white;

    final correct = _questions[_currentIndex].correctAnswer;

    if (option == correct) {
      return Colors.green.shade100;
    }

    if (option == _selectedAnswer && option != correct) {
      return Colors.red.shade100;
    }

    return Colors.white;
  }

  Color _getBorderColor(String option) {
    if (!_answered) return Colors.grey.shade300;

    final correct = _questions[_currentIndex].correctAnswer;

    if (option == correct) {
      return Colors.green;
    }

    if (option == _selectedAnswer && option != correct) {
      return Colors.red;
    }

    return Colors.grey.shade300;
  }

  IconData? _getAnswerIcon(String option) {
    if (!_answered) return null;

    final correct = _questions[_currentIndex].correctAnswer;

    if (option == correct) {
      return Icons.check_circle;
    }

    if (option == _selectedAnswer && option != correct) {
      return Icons.cancel;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _questions.isEmpty
        ? 0.0
        : (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Programming Quiz')),
      body: _isLoading
          ? _buildLoadingState()
          : _errorMessage != null
          ? _buildErrorState()
          : _questions.isEmpty
          ? _buildEmptyState()
          : _buildQuizContent(progress),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/images/loading_image.svg', height: 120),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text(
              'Loading quiz questions...',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please wait while the app fetches quiz data.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 60, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text(
                  'Failed to load quiz',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  _errorMessage ?? 'Unknown error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loadQuestions,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text('No questions available.', style: TextStyle(fontSize: 18)),
    );
  }

  Widget _buildQuizContent(double progress) {
    final question = _questions[_currentIndex];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: TextStyle(
                      color: Colors.indigo.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (question.category != null)
                        Chip(
                          avatar: const Icon(Icons.category, size: 18),
                          label: Text(question.category!),
                        ),
                      if (question.difficulty != null)
                        Chip(
                          avatar: const Icon(Icons.bolt, size: 18),
                          label: Text(question.difficulty!),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question.question,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                ..._shuffledOptions.map(
                  (option) => AnswerButton(
                    text: option,
                    onTap: _answered ? null : () => _selectAnswer(option),
                    backgroundColor: _getAnswerColor(option),
                    borderColor: _getBorderColor(option),
                    icon: _getAnswerIcon(option),
                  ),
                ),
                if (_answered) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            _selectedAnswer == question.correctAnswer
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: _selectedAnswer == question.correctAnswer
                                ? Colors.green
                                : Colors.red,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedAnswer == question.correctAnswer
                                  ? 'Correct! Great job.'
                                  : 'Incorrect. The correct answer is: ${question.correctAnswer}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _answered ? _goToNextQuestion : null,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                _currentIndex == _questions.length - 1
                    ? 'Finish Quiz'
                    : 'Next Question',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
