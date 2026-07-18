import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'portal_layout.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class ResumePage extends StatefulWidget {
  const ResumePage({super.key});

  @override
  State<ResumePage> createState() => _ResumePageState();
}

class _ResumePageState extends State<ResumePage> {
  final _resumeController = TextEditingController();
  final _careerController = TextEditingController();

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
    _resumeController.dispose();
    _careerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Resume Analyzer',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Resume Analyzer',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Paste your resume to get ATS compatibility scores, missing skills, and improvement suggestions.',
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
                      labelText: 'Target Career',
                      hintText: 'e.g., Software Engineer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _resumeController,
                    decoration: const InputDecoration(
                      labelText: 'Resume Text',
                      hintText: 'Paste your full resume here...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 12,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isLoadingResume
                          ? null
                          : () async {
                              try {
                                await provider.analyzeResume(
                                  _resumeController.text,
                                  _careerController.text,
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
                      child: provider.isLoadingResume
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Analyze Resume', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            if (provider.resumeAnalysis != null) ...[
              const SizedBox(height: 32),
              _buildResults(provider.resumeAnalysis!),
            ],
            const SizedBox(height: 60),
            const PageFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(Map<String, dynamic> analysis) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: CircularProgressIndicator(
                      value: (analysis['atsScore'] ?? 70) / 100,
                      strokeWidth: 8,
                      backgroundColor: const Color(0xFFF1F5F9),
                      color: const Color(0xFF0052CC),
                    ),
                  ),
                  Text(
                    '${analysis['atsScore'] ?? 70}%',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0052CC)),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              const Expanded(
                child: Text(
                  'ATS Compatibility Score',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (analysis['summary'] != null) ...[
            Text(analysis['summary'], style: const TextStyle(color: Colors.black54, height: 1.5)),
            const SizedBox(height: 24),
          ],
          _listSection('Strengths', analysis['strengths'], const Color(0xFF166534)),
          _listSection('Areas to Improve', analysis['weaknesses'], Colors.orange.shade800),
          _listSection('Missing Skills', analysis['missingSkills'], const Color(0xFF0052CC)),
          _listSection('Improvement Suggestions', analysis['improvements'], const Color(0xFF8A3FFC)),
          if (analysis['keywordSuggestions'] != null) ...[
            const SizedBox(height: 16),
            const Text('Keyword Suggestions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (analysis['keywordSuggestions'] as List)
                  .map((k) => Chip(label: Text(k.toString())))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _listSection(String title, dynamic items, Color color) {
    if (items == null || (items as List).isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                    Expanded(child: Text(item.toString(), style: const TextStyle(color: Colors.black54))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
