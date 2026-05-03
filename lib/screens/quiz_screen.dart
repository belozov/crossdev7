import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../logic/quiz_controller.dart';
import '../widgets/answer_option_tile.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final QuizController _controller;

  @override
  void initState() {
    super.initState();
    _controller = QuizController(questions: sampleQuestions);
  }

  void _restartQuiz() {
    setState(() {
      _controller.reset();
    });
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _goNext() {
    if (_controller.isLastQuestion) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(
            score: _controller.score,
            totalQuestions: _controller.totalQuestions,
            onRestart: _restartQuiz,
          ),
        ),
      );
      return;
    }

    setState(() {
      _controller.goToNextQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _controller.currentQuestion;
    final selectedAnswer = _controller.getSelectedAnswer(question.id);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          children: [
            Text(
              'Question ${_controller.currentIndex + 1} of ${_controller.totalQuestions}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                value: _controller.progress,
                minHeight: 6,
                backgroundColor: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shadowColor: Colors.black12,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: question.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          question.category.toUpperCase(),
                          style: TextStyle(
                            color: question.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        question.question,
                        key: const Key('question_text'),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              height: 1.3,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Select the correct answer:',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    final option = question.options[index];
                    return AnswerOptionTile(
                      text: option,
                      isSelected: selectedAnswer == option,
                      onTap: () {
                        setState(() {
                          _controller.answerCurrentQuestion(option);
                        });
                      },
                    );
                  },
                ),
              ),
              if (selectedAnswer != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: question.isCorrect(selectedAnswer)
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: question.isCorrect(selectedAnswer)
                          ? Colors.green.shade200
                          : Colors.orange.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        question.isCorrect(selectedAnswer)
                            ? Icons.check_circle
                            : Icons.info_outline,
                        color: question.isCorrect(selectedAnswer)
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          question.isCorrect(selectedAnswer)
                              ? 'Correct! ${question.explanation}'
                              : 'Keep going! ${question.explanation}',
                          style: TextStyle(
                            color: question.isCorrect(selectedAnswer)
                                ? Colors.green.shade900
                                : Colors.orange.shade900,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _controller.isFirstQuestion
                          ? null
                          : () {
                              setState(() {
                                _controller.goToPreviousQuestion();
                              });
                            },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      key: const Key('next_question_button'),
                      onPressed: selectedAnswer == null ? null : _goNext,
                      child: Text(
                        _controller.isLastQuestion ? 'Finish Quiz' : 'Next Question',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}