import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'portal_layout.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';

class AssessmentPage extends StatefulWidget {
  const AssessmentPage({super.key});

  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  int _currentStep = 0;
  String? _education;
  String? _stream;
  String? _workStyle;

  // Form controllers
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  final Map<String, dynamic> _answers = {
    'education': '',
    'marks': '',
    'stream': '',
    'skills': '',
    'interests': '',
    'hobbies': '',
    'personality': '',
    'careerGoals': '',
    'workStyle': '',
  };

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Assessment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Career Assessment',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Answer these questions to get personalized career recommendations.',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 32),
          // Steps indicator
          Row(
            children: List.generate(4, (index) {
              final isActive = index == _currentStep;
              final isCompleted = index < _currentStep;
              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? const Color(0xFF0052CC)
                            : isActive
                                ? const Color(0xFFE0E7FF)
                                : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, color: Colors.white)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isActive
                                      ? const Color(0xFF0052CC)
                                      : Colors.black45,
                                ),
                              ),
                      ),
                    ),
                    if (index < 3)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          height: 2,
                          color: isCompleted
                              ? const Color(0xFF0052CC)
                              : const Color(0xFFF1F5F9),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 40),
          // Form steps
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _getStepContent(),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentStep > 0)
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _currentStep--;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Back',
                          style: TextStyle(
                              color: Color(0xFF0052CC),
                              fontWeight: FontWeight.bold),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    ElevatedButton(
                      onPressed: careerProvider.isLoadingAssessment
                          ? null
                          : () async {
                              if (_formKeys[_currentStep].currentState!.validate()) {
                                _formKeys[_currentStep].currentState!.save();

                                if (_currentStep < 3) {
                                  setState(() {
                                    _currentStep++;
                                  });
                                } else {
                                  try {
                                    await careerProvider.takeAssessment(_answers);
                                    if (context.mounted) {
                                      context.go('/dashboard');
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      showAppSnackBar(
                                        context,
                                        careerProvider.errorMessage ?? 'Assessment failed. Please try again.',
                                        isError: true,
                                      );
                                    }
                                  }
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0052CC),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: careerProvider.isLoadingAssessment
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _currentStep < 3 ? 'Next' : 'Get Recommendations',
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStepContent() {
    switch (_currentStep) {
      case 0:
        return Form(
          key: _formKeys[0],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Education Background',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Current Education Level',
                  border: OutlineInputBorder(),
                ),
                initialValue: _education,
                items: const [
                  DropdownMenuItem(value: '10th', child: Text('10th Grade')),
                  DropdownMenuItem(value: '12th', child: Text('12th Grade')),
                  DropdownMenuItem(
                      value: 'undergraduate', child: Text('Undergraduate')),
                  DropdownMenuItem(value: 'graduate', child: Text('Graduate')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) => setState(() => _education = value),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Please select an option' : null,
                onSaved: (value) => _answers['education'] = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Stream / Field (if applicable)',
                  border: OutlineInputBorder(),
                ),
                initialValue: _stream,
                items: const [
                  DropdownMenuItem(value: 'science', child: Text('Science')),
                  DropdownMenuItem(value: 'commerce', child: Text('Commerce')),
                  DropdownMenuItem(value: 'arts', child: Text('Arts')),
                  DropdownMenuItem(
                      value: 'engineering', child: Text('Engineering')),
                  DropdownMenuItem(value: 'medical', child: Text('Medical')),
                  DropdownMenuItem(value: 'none', child: Text('Not applicable')),
                ],
                onChanged: (value) => setState(() => _stream = value),
                onSaved: (value) => _answers['stream'] = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Marks / GPA / Percentage',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => _answers['marks'] = value ?? '',
              ),
            ],
          ),
        );
      case 1:
        return Form(
          key: _formKeys[1],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Skills & Interests',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Current Skills (comma separated)',
                  hintText: 'e.g., Python, Painting, Public Speaking',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (value) => _answers['skills'] = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Interests (comma separated)',
                  hintText: 'e.g., Technology, Design, Business',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                onSaved: (value) => _answers['interests'] = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Hobbies',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => _answers['hobbies'] = value ?? '',
              ),
            ],
          ),
        );
      case 2:
        return Form(
          key: _formKeys[2],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Personality & Work Style',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'How would you describe yourself?',
                  hintText: 'e.g., Creative, Analytical, Team player',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => _answers['personality'] = value ?? '',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Preferred Work Style',
                  border: OutlineInputBorder(),
                ),
                initialValue: _workStyle,
                items: const [
                  DropdownMenuItem(value: 'remote', child: Text('Remote')),
                  DropdownMenuItem(value: 'office', child: Text('In-office')),
                  DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
                  DropdownMenuItem(value: 'flexible', child: Text('Flexible')),
                ],
                onChanged: (value) => setState(() => _workStyle = value),
                onSaved: (value) => _answers['workStyle'] = value ?? '',
              ),
            ],
          ),
        );
      case 3:
        return Form(
          key: _formKeys[3],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Career Goals',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'What are your career goals?',
                  hintText:
                      'e.g., Want to work in AI, Start my own business, Become a doctor',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => _answers['careerGoals'] = value ?? '',
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
