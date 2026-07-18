import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'portal_layout.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class InterviewPage extends StatefulWidget {
  const InterviewPage({super.key});

  @override
  State<InterviewPage> createState() => _InterviewPageState();
}

class _InterviewPageState extends State<InterviewPage> {
  final _careerController = TextEditingController();
  String _experienceLevel = 'Entry Level';
  int _expandedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CareerProvider>(context, listen: false);
      final topCareer = provider.topRecommendedCareer;
      if (topCareer != null) {
        _careerController.text = topCareer;
      }
    });
  }

  @override
  void dispose() {
    _careerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Mock Interview',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Mock Interview',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Practice with AI-generated interview questions, model answers, and feedback.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _careerController,
                    decoration: const InputDecoration(
                      labelText: 'Career / Job Title',
                      hintText: 'e.g., Data Scientist',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Experience Level',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _experienceLevel,
                    items: const [
                      DropdownMenuItem(value: 'Entry Level', child: Text('Entry Level')),
                      DropdownMenuItem(value: 'Mid Level', child: Text('Mid Level')),
                      DropdownMenuItem(value: 'Senior Level', child: Text('Senior Level')),
                    ],
                    onChanged: (v) => setState(() => _experienceLevel = v ?? 'Entry Level'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isLoadingInterview
                          ? null
                          : () async {
                              setState(() => _expandedIndex = -1);
                              try {
                                await provider.generateMockInterview(
                                  _careerController.text,
                                  _experienceLevel,
                                );
                              } catch (e) {
                                if (context.mounted) {
                                  showAppSnackBar(
                                    context,
                                    provider.errorMessage ?? e.toString(),
                                    isError: true,
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0052CC),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: provider.isLoadingInterview
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Generate Questions', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            if (provider.mockInterview != null &&
                provider.mockInterview!['questions'] != null) ...[
              const SizedBox(height: 32),
              Text(
                'Interview for ${provider.mockInterview!['career'] ?? _careerController.text}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...(provider.mockInterview!['questions'] as List).asMap().entries.map((entry) {
                final index = entry.key;
                final q = entry.value;
                final isExpanded = _expandedIndex == index;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE0E7FF),
                          child: Text('${index + 1}', style: const TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold)),
                        ),
                        title: Text(q['question'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: q['type'] != null
                            ? Text(q['type'], style: const TextStyle(color: Color(0xFF8A3FFC), fontSize: 12))
                            : null,
                        trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                        onTap: () => setState(() => _expandedIndex = isExpanded ? -1 : index),
                      ),
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Model Answer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 8),
                              Text(q['modelAnswer'] ?? '', style: const TextStyle(color: Colors.black54, height: 1.5)),
                              if (q['tips'] != null) ...[
                                const SizedBox(height: 16),
                                const Text('Tips', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 8),
                                ...(q['tips'] as List).map((tip) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text('• $tip', style: const TextStyle(color: Colors.black54)),
                                    )),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 60),
            const PageFooter(),
          ],
        ),
      ),
    );
  }
}
