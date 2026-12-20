
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'interview_screen.dart';

class InterviewSetupScreen extends StatefulWidget {
  const InterviewSetupScreen({super.key});

  @override
  State<InterviewSetupScreen> createState() => _InterviewSetupScreenState();
}

class _InterviewSetupScreenState extends State<InterviewSetupScreen> {
  final Color primary = const Color(0xFF7651B5);
  final Color textColor = const Color(0xFF302447);

  String? selectedRole;
  String selectedExperience = 'Fresher';
  String selectedType = 'Mixed';
  bool isLoading = false;

  final List<String> roles = [
    'Software Developer',
    'Flutter Developer',
    'Frontend Developer',
    'Backend Developer',
    'Data Analyst',
    'Python Developer',
    'Java Developer',
    'AI/ML Engineer',
  ];

  Widget buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 9),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8F5FD),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFE8DFF5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFE8DFF5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: primary, width: 1.5),
            ),
          ),
          hint: const Text('Select an option'),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> startInterview() async {
    if (selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a job role first.')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http
          .post(
            Uri.parse('http://127.0.0.1:8000/interview/generate'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'role': selectedRole,
              'experience': selectedExperience,
              'interview_type': selectedType,
            }),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> questions = data['questions'];

        if (!mounted) return;

        if (questions.isEmpty) {
          throw Exception('No interview questions were generated.');
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InterviewScreen(
              role: selectedRole!,
              experience: selectedExperience,
              interviewType: selectedType,
              questions: questions,
            ),
          ),
        );
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['detail']?.toString() ?? 'Failed to generate questions.',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2EEFA),
        elevation: 0,
        iconTheme: IconThemeData(color: primary),
        title: Text(
          'Interview Preparation',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(23),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF8060C5),
                            Color(0xFFB29AE9),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Prepare for your next interview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Customize your practice session and get ready to answer with confidence.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Set up your interview',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Choose your preferences to personalize your practice.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 23),
                    buildDropdown(
                      label: 'Target Job Role',
                      value: selectedRole,
                      items: roles,
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    buildDropdown(
                      label: 'Experience Level',
                      value: selectedExperience,
                      items: const [
                        'Fresher',
                        '0-1 Years',
                        '1-3 Years',
                        '3-5 Years',
                        '5+ Years',
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedExperience = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Interview Type',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: ['Technical', 'HR', 'Mixed'].map((type) {
                        final isSelected = selectedType == type;

                        return ChoiceChip(
                          label: Text(type),
                          selected: isSelected,
                          onSelected: isLoading
                              ? null
                              : (_) {
                                  setState(() {
                                    selectedType = type;
                                  });
                                },
                          selectedColor: const Color(0xFFE7DCFA),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? primary : textColor,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? primary
                                : const Color(0xFFE8DFF5),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : startInterview,
                        icon: isLoading
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.arrow_forward_rounded),
                        label: Text(
                          isLoading ? 'Generating Questions...' : 'Start Interview',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: primary.withValues(alpha: 0.7),
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'Your practice session is designed around your career goals.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
