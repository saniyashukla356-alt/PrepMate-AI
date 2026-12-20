import 'dart:async';import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'interview_evaluation_screen.dart';

class InterviewScreen extends StatefulWidget {
  final String role;
  final String experience;
  final String interviewType; final List<dynamic> questions;

  const InterviewScreen({
    super.key,
    required this.role,
    required this.experience,
    required this.interviewType,
    required this.questions,
  });

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final Color primary = const Color(0xFF7651B5);
  final Color textColor = const Color(0xFF302447);

  late List<TextEditingController> answerControllers;
  int currentQuestionIndex = 0;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    answerControllers = List.generate(
      widget.questions.length,
      (index) => TextEditingController(),
    );
  }

  @override
  void dispose() {
    for (final controller in answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void nextQuestion() {
    if (isSubmitting) return;

    if (answerControllers[currentQuestionIndex].text.trim().isEmpty) {
      showMessage('Please enter your answer before continuing.');
      return;
    }

    if (currentQuestionIndex < widget.questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
    } else {
      showSubmitDialog();
    }
  }

  void previousQuestion() {
    if (currentQuestionIndex > 0 && !isSubmitting) {
      setState(() {
        currentQuestionIndex--;
      });
    }
  }

  Future<void> submitInterview() async {
    if (isSubmitting) return;

    final unansweredIndex = answerControllers.indexWhere(
      (controller) => controller.text.trim().isEmpty,
    );

    if (unansweredIndex != -1) {
      setState(() {
        currentQuestionIndex = unansweredIndex;
      });
      showMessage('Please answer all questions before submitting.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final answers = List.generate(
      widget.questions.length,
      (index) => {
        'question':
            widget.questions[index]['question']?.toString() ?? '',
        'category':
            widget.questions[index]['category']?.toString() ?? 'General',
        'answer': answerControllers[index].text.trim(),
      },
    );

    try {
      final response = await http
          .post(
            Uri.parse('http://127.0.0.1:8000/interview/evaluate'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'role': widget.role,
              'experience': widget.experience,
              'interview_type': widget.interviewType,
              'answers': answers,
            }),
          )
          .timeout(const Duration(seconds: 120));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          showMessage('Invalid evaluation response received.');
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => InterviewEvaluationScreen(
              evaluation: decoded,
              role: widget.role,
            ),
          ),
        );
      } else {
        String errorMessage = 'Evaluation failed. Please try again.';

        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map && errorData['detail'] != null) {
            errorMessage = errorData['detail'].toString();
          }
        } catch (_) {}

        showMessage(errorMessage);
      }
    } on TimeoutException {
      showMessage('Evaluation is taking too long. Please try again.');
    } catch (error) {
      showMessage('Could not connect to the server. Please check backend.');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  void showSubmitDialog() {
    final answeredCount = answerControllers
        .where((controller) => controller.text.trim().isNotEmpty)
        .length;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Submit Interview?'),
        content: Text(
          'You have answered $answeredCount out of ${widget.questions.length} questions. Are you ready to submit your interview?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Continue Editing'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              submitInterview();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No interview questions available.'),
        ),
      );
    }

    final question = widget.questions[currentQuestionIndex];
    final questionText = question['question']?.toString() ?? '';
    final category = question['category']?.toString() ?? 'General';
    final isLastQuestion =
        currentQuestionIndex == widget.questions.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2EEFA),
        elevation: 0,
        iconTheme: IconThemeData(color: primary),
        title: Text(
          'Mock Interview',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF8060C5),
                          Color(0xFFB29AE9),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.role,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${widget.experience} • ${widget.interviewType} Interview',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${currentQuestionIndex + 1} of ${widget.questions.length}',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${(((currentQuestionIndex + 1) / widget.questions.length) * 100).round()}% Completed',
                        style: TextStyle(
                          color: primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value:
                          (currentQuestionIndex + 1) / widget.questions.length,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE8DFF5),
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: const Color(0xFFE8DFF5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7DCFA),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          questionText,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'Your Answer',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: answerControllers[currentQuestionIndex],
                    minLines: 6,
                    maxLines: 10,
                    enabled: !isSubmitting,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Type your answer here...',
                      hintStyle: const TextStyle(
                        color: Colors.black38,
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(17),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFE8DFF5),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFE8DFF5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      if (currentQuestionIndex > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isSubmitting ? null : previousQuestion,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Previous'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primary,
                              side: BorderSide(color: primary),
                              minimumSize: const Size(0, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),
                      if (currentQuestionIndex > 0)
                        const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isSubmitting ? null : nextQuestion,
                          icon: isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  isLastQuestion
                                      ? Icons.check_rounded
                                      : Icons.arrow_forward_rounded,
                                ),
                          label: Text(
                            isSubmitting
                                ? 'Evaluating...'
                                : isLastQuestion
                                    ? 'Submit Interview'
                                    : 'Next Question',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 52),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Take your time and answer confidently.',
                      style: TextStyle(
                        color: Colors.black45,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
