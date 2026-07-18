import 'package:flutter/material.dart';
import 'portal_layout.dart';
import 'package:provider/provider.dart';
import 'providers/career_provider.dart';
import 'core/app_utils.dart';
import 'widgets/page_footer.dart';

class ScholarshipsPage extends StatefulWidget {
  const ScholarshipsPage({super.key});

  @override
  State<ScholarshipsPage> createState() => _ScholarshipsPageState();
}

class _ScholarshipsPageState extends State<ScholarshipsPage> {
  final TextEditingController _fieldController = TextEditingController();
  final TextEditingController _educationLevelController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Scholarships',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Scholarship Recommendations',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Find scholarships that match your profile and goals.',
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
                  const Text(
                    'Your Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _fieldController,
                    decoration: const InputDecoration(
                      labelText: 'Field of Study',
                      hintText: 'e.g., Engineering, Business, Arts',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _educationLevelController,
                    decoration: const InputDecoration(
                      labelText: 'Education Level',
                      hintText: 'e.g., High School, Undergraduate, Graduate',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: careerProvider.isLoadingScholarships ? null : () async {
                        try {
                          await careerProvider.getScholarshipRecommendations(
                            _fieldController.text,
                            _educationLevelController.text,
                          );
                        } catch (e) {
                          if (context.mounted) {
                            showAppSnackBar(
                              context,
                              careerProvider.errorMessage ?? e.toString(),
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
                      child: careerProvider.isLoadingScholarships
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Find Scholarships', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            if (careerProvider.scholarshipRecommendations != null && careerProvider.scholarshipRecommendations!['scholarships'] != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recommended Scholarships',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  ...(careerProvider.scholarshipRecommendations!['scholarships'] as List).asMap().entries.map((entry) {
                    final index = entry.key;
                    final scholarship = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scholarship['name'] ?? 'Scholarship $index',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (scholarship['amount'] != null)
                            Row(
                              children: [
                                const Icon(Icons.attach_money, size: 18, color: Color(0xFF8A3FFC)),
                                const SizedBox(width: 8),
                                Text(
                                  scholarship['amount'],
                                  style: const TextStyle(
                                    color: Color(0xFF8A3FFC),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          if (scholarship['deadline'] != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 18, color: Color(0xFF64748B)),
                                const SizedBox(width: 8),
                                Text(
                                  'Deadline: ${scholarship['deadline']}',
                                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (scholarship['description'] != null)
                            Text(
                              scholarship['description'],
                              style: const TextStyle(color: Colors.black87, fontSize: 15, height: 1.5),
                            ),
                          if (scholarship['eligibility'] != null) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Eligibility:',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            ...(scholarship['eligibility'] as List).map((el) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• $el',
                                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                                  ),
                                )),
                          ],
                          if (scholarship['applicationLink'] != null) ...[
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                final link = scholarship['applicationLink'] as String?;
                                if (link != null && link.isNotEmpty) {
                                  openExternalUrl(link);
                                } else {
                                  showAppSnackBar(context, 'Application link not available for this scholarship.');
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8A3FFC),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text(
                                'Apply Now',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 60),
              const PageFooter(),
          ],
        ),
      ),
    );
  }
}
