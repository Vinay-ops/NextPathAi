import 'package:flutter/material.dart';
import 'portal_layout.dart';
import 'package:provider/provider.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _careerController = TextEditingController();
  final TextEditingController _career1Controller = TextEditingController();
  final TextEditingController _career2Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final topCareer = Provider.of<CareerProvider>(context, listen: false).topRecommendedCareer;
      if (topCareer != null) {
        _careerController.text = topCareer;
        _career1Controller.text = topCareer;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _careerController.dispose();
    _career1Controller.dispose();
    _career2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Career Insights',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Career Insights & Future Trends', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Discover industry trends, salary data, and compare careers side by side.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF0052CC),
              unselectedLabelColor: Colors.black54,
              indicatorColor: const Color(0xFF0052CC),
              tabs: const [
                Tab(text: 'Career Trends'),
                Tab(text: 'Compare Careers'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 700,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTrendsTab(careerProvider),
                  _buildCompareTab(careerProvider),
                ],
              ),
            ),
            const SizedBox(height: 60),
            const PageFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendsTab(CareerProvider provider) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Search for a Career', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: _careerController,
                  decoration: const InputDecoration(
                    labelText: 'Career Title',
                    hintText: 'e.g., Software Engineer, Data Scientist',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.isLoadingTrends
                        ? null
                        : () async {
                            try {
                              await provider.getCareerTrends(_careerController.text);
                            } catch (e) {
                              if (mounted) {
                                showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0052CC),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: provider.isLoadingTrends
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Get Insights', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          if (provider.careerTrends != null) ...[
            const SizedBox(height: 32),
            _buildTrendsResults(provider.careerTrends!),
          ],
        ],
      ),
    );
  }

  Widget _buildCompareTab(CareerProvider provider) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Compare Two Careers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: _career1Controller,
                  decoration: const InputDecoration(labelText: 'Career 1', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _career2Controller,
                  decoration: const InputDecoration(labelText: 'Career 2', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.isLoadingComparison
                        ? null
                        : () async {
                            try {
                              await provider.compareCareers(_career1Controller.text, _career2Controller.text);
                            } catch (e) {
                              if (mounted) {
                                showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0052CC),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: provider.isLoadingComparison
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Compare Careers', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          if (provider.careerComparison != null) ...[
            const SizedBox(height: 32),
            _buildComparisonResults(provider.careerComparison!),
          ],
        ],
      ),
    );
  }

  Widget _buildTrendsResults(Map<String, dynamic> trends) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Insights for ${trends['career']}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          if (trends['overview'] != null) _section('Overview', Text(trends['overview'], style: const TextStyle(color: Colors.black54, height: 1.5))),
          if (trends['salaryRange'] != null) _section('Salary Range', Text(trends['salaryRange'], style: const TextStyle(color: Colors.black54))),
          if (trends['growthOutlook'] != null) _section('Growth Outlook', Text(trends['growthOutlook'], style: const TextStyle(color: Colors.black54, height: 1.5))),
          if (trends['keySkills'] != null)
            _section(
              'Key Skills',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (trends['keySkills'] as List)
                    .map((s) => Chip(label: Text(s.toString()), backgroundColor: const Color(0xFFE0E7FF)))
                    .toList(),
              ),
            ),
          if (trends['futureTrends'] != null)
            _section(
              'Future Trends',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: (trends['futureTrends'] as List)
                    .map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold)),
                              Expanded(child: Text(t.toString(), style: const TextStyle(color: Colors.black54, height: 1.5))),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          if (trends['topIndustries'] != null)
            _section(
              'Top Industries',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (trends['topIndustries'] as List)
                    .map((i) => Chip(label: Text(i.toString()), backgroundColor: const Color(0xFFF3E8FF)))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildComparisonResults(Map<String, dynamic> comparison) {
    final comp = comparison['comparison'] as Map<String, dynamic>?;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${comparison['career1']} vs ${comparison['career2']}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          if (comp != null) ...[
            _compareRow('Salary', comp['salary']),
            _compareRow('Growth', comp['growth']),
            _compareRow('Demand', comp['demand']),
            _compareRow('Difficulty', comp['difficulty']),
          ],
          if (comparison['recommendation'] != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AI Recommendation', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0052CC))),
                  const SizedBox(height: 8),
                  Text(comparison['recommendation'], style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _compareRow(String label, Map<String, dynamic>? data) {
    if (data == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _compareCell(data['career1']?.toString() ?? '')),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('vs', style: TextStyle(color: Colors.black38))),
              Expanded(child: _compareCell(data['career2']?.toString() ?? '')),
            ],
          ),
          if (data['winner'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Winner: ${data['winner']}', style: const TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _compareCell(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }

  Widget _section(String title, Widget content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }
}
