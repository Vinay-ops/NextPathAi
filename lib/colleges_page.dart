import 'package:flutter/material.dart';
import 'portal_layout.dart';
import 'package:provider/provider.dart';
import 'providers/career_provider.dart';
import 'core/app_utils.dart';
import 'widgets/page_footer.dart';

class CollegesPage extends StatefulWidget {
  const CollegesPage({super.key});

  @override
  State<CollegesPage> createState() => _CollegesPageState();
}

class _CollegesPageState extends State<CollegesPage> {
  final TextEditingController _careerController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _educationLevelController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Colleges',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'College Recommendations',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Get AI-powered college recommendations based on your goals.',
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
                    'Tell Us Your Preferences',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _careerController,
                    decoration: const InputDecoration(
                      labelText: 'Field of Study / Career',
                      hintText: 'e.g., Computer Science, Medicine',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Preferred Location (Optional)',
                      hintText: 'e.g., California, New York',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _budgetController,
                    decoration: const InputDecoration(
                      labelText: 'Budget Range (Optional)',
                      hintText: 'e.g., ₹2,00,000 - ₹5,00,000 per year',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _educationLevelController,
                    decoration: const InputDecoration(
                      labelText: 'Current Education Level',
                      hintText: 'e.g., 10th Grade, 12th Grade, Undergraduate',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: careerProvider.isLoadingColleges ? null : () async {
                        try {
                          await careerProvider.getCollegeRecommendations(
                            _careerController.text,
                            _locationController.text,
                            _budgetController.text,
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
                      child: careerProvider.isLoadingColleges
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Find Colleges', style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            if (careerProvider.collegeRecommendations != null && careerProvider.collegeRecommendations!['colleges'] != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recommended Colleges',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  ...(careerProvider.collegeRecommendations!['colleges'] as List).asMap().entries.map((entry) {
                    final index = entry.key;
                    final college = entry.value;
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
                            college['name'] ?? 'College $index',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (college['location'] != null)
                            Text(
                              college['location'],
                              style: const TextStyle(color: Colors.black54, fontSize: 14),
                            ),
                          const SizedBox(height: 16),
                          if (college['description'] != null)
                            Text(
                              college['description'],
                              style: const TextStyle(color: Colors.black87, fontSize: 15, height: 1.5),
                            ),
                          if (college['programs'] != null) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Key Programs:',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: (college['programs'] as List)
                                  .map((program) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE0E7FF),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          program,
                                          style: const TextStyle(
                                            color: Color(0xFF0052CC),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ],
                          if (college['tuition'] != null) ...[
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.attach_money, size: 18, color: Color(0xFF8A3FFC)),
                                const SizedBox(width: 8),
                                Text(
                                  'Tuition: ${college['tuition']}',
                                  style: const TextStyle(
                                    color: Color(0xFF8A3FFC),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (college['admissionRequirements'] != null) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Admission Requirements:',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            ...(college['admissionRequirements'] as List).map((req) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• $req',
                                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                                  ),
                                )),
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
