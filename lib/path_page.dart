import 'package:flutter/material.dart';
import 'portal_layout.dart';
import 'package:provider/provider.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class PathPage extends StatefulWidget {
  const PathPage({super.key});

  @override
  State<PathPage> createState() => _PathPageState();
}

class _PathPageState extends State<PathPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _currentSkillsController = TextEditingController();
  final TextEditingController _targetCareerController = TextEditingController();
  final TextEditingController _timelineController = TextEditingController();
  final TextEditingController _courseCareerController = TextEditingController();
  String _skillLevel = 'Beginner';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CareerProvider>(context, listen: false);
      final topCareer = provider.topRecommendedCareer;
      if (topCareer != null) {
        _targetCareerController.text = topCareer;
        _courseCareerController.text = topCareer;
      }
      final answers = provider.lastAssessmentAnswers;
      if (answers != null && answers['skills'] != null) {
        _currentSkillsController.text = answers['skills'].toString();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _currentSkillsController.dispose();
    _targetCareerController.dispose();
    _timelineController.dispose();
    _courseCareerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Career Path',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Learning Path', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Map your journey from where you are now to where you want to be.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF0052CC),
              unselectedLabelColor: Colors.black54,
              indicatorColor: const Color(0xFF0052CC),
              tabs: const [
                Tab(text: 'Roadmap'),
                Tab(text: 'Skill Gap'),
                Tab(text: 'Courses'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 700,
              child: TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(child: _buildRoadmapTab(careerProvider)),
                  SingleChildScrollView(child: _buildSkillGapTab(careerProvider)),
                  SingleChildScrollView(child: _buildCoursesTab(careerProvider)),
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

  Widget _buildRoadmapTab(CareerProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputCard(
          title: 'Generate Your Personalized Roadmap',
          children: [
            TextField(
              controller: _currentSkillsController,
              decoration: const InputDecoration(
                labelText: 'Current Skills (comma separated)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetCareerController,
              decoration: const InputDecoration(labelText: 'Target Career', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _timelineController,
              decoration: const InputDecoration(labelText: 'Timeline (e.g., 6 months)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            _submitButton(
              loading: provider.isLoadingRoadmap,
              label: 'Generate Roadmap',
              onPressed: () async {
                try {
                  await provider.generateRoadmap(
                    _currentSkillsController.text,
                    _targetCareerController.text,
                    _timelineController.text,
                  );
                } catch (e) {
                  if (mounted) {
                    showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                  }
                }
              },
            ),
          ],
        ),
        if (provider.roadmap != null && provider.roadmap!['roadmap'] != null) ...[
          const SizedBox(height: 32),
          _buildRoadmapResults(provider.roadmap!),
        ],
      ],
    );
  }

  Widget _buildSkillGapTab(CareerProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputCard(
          title: 'AI Skill Gap Analysis',
          children: [
            TextField(
              controller: _currentSkillsController,
              decoration: const InputDecoration(labelText: 'Current Skills', border: OutlineInputBorder()),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetCareerController,
              decoration: const InputDecoration(labelText: 'Target Career', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            _submitButton(
              loading: provider.isLoadingSkillGap,
              label: 'Analyze Skill Gap',
              onPressed: () async {
                try {
                  await provider.getSkillGap(_currentSkillsController.text, _targetCareerController.text);
                } catch (e) {
                  if (mounted) {
                    showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                  }
                }
              },
            ),
          ],
        ),
        if (provider.skillGapResult != null) ...[
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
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
                            value: (provider.skillGapResult!['overallReadiness'] ?? 50) / 100,
                            strokeWidth: 8,
                            color: const Color(0xFF0052CC),
                          ),
                        ),
                        Text(
                          '${provider.skillGapResult!['overallReadiness'] ?? 50}%',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0052CC)),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    const Text('Overall Readiness', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),
                if (provider.skillGapResult!['missingSkills'] != null) ...[
                  const Text('Missing Skills', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (provider.skillGapResult!['missingSkills'] as List)
                        .map((s) => Chip(label: Text(s.toString()), backgroundColor: const Color(0xFFFFE4E6)))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                if (provider.skillGapResult!['learningPriorities'] != null)
                  ...(provider.skillGapResult!['learningPriorities'] as List).map((p) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p['skill'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(p['reason'] ?? '', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(p['priority'] ?? '', style: const TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold, fontSize: 12)),
                                Text(p['estimatedTime'] ?? '', style: const TextStyle(fontSize: 11, color: Colors.black45)),
                              ],
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCoursesTab(CareerProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputCard(
          title: 'AI Course Recommendations',
          children: [
            TextField(
              controller: _courseCareerController,
              decoration: const InputDecoration(labelText: 'Career / Field', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Skill Level', border: OutlineInputBorder()),
              initialValue: _skillLevel,
              items: const [
                DropdownMenuItem(value: 'Beginner', child: Text('Beginner')),
                DropdownMenuItem(value: 'Intermediate', child: Text('Intermediate')),
                DropdownMenuItem(value: 'Advanced', child: Text('Advanced')),
              ],
              onChanged: (v) => setState(() => _skillLevel = v ?? 'Beginner'),
            ),
            const SizedBox(height: 20),
            _submitButton(
              loading: provider.isLoadingCourses,
              label: 'Find Courses',
              onPressed: () async {
                try {
                  await provider.getCourseRecommendations(_courseCareerController.text, _skillLevel);
                } catch (e) {
                  if (mounted) {
                    showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                  }
                }
              },
            ),
          ],
        ),
        if (provider.courseRecommendations != null && provider.courseRecommendations!['courses'] != null) ...[
          const SizedBox(height: 32),
          ...(provider.courseRecommendations!['courses'] as List).map((course) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(course['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(course['description'] ?? '', style: const TextStyle(color: Colors.black54)),
                          const SizedBox(height: 8),
                          Text(
                            '${course['platform']} • ${course['duration']} • ${course['level']}',
                            style: const TextStyle(fontSize: 12, color: Colors.black45),
                          ),
                        ],
                      ),
                    ),
                    if (course['url'] != null)
                      IconButton(
                        onPressed: () => openExternalUrl(course['url']),
                        icon: const Icon(Icons.open_in_new, color: Color(0xFF0052CC)),
                      ),
                  ],
                ),
              )),
        ],
      ],
    );
  }

  Widget _inputCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _submitButton({required bool loading, required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0052CC),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(label, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildRoadmapResults(Map<String, dynamic> roadmap) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Personalized Roadmap', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          if (roadmap['overview'] != null) ...[
            const SizedBox(height: 8),
            Text(roadmap['overview'], style: const TextStyle(color: Colors.black54, fontSize: 16)),
          ],
          const SizedBox(height: 32),
          ...(roadmap['roadmap'] as List).asMap().entries.map((entry) {
            final index = entry.key + 1;
            final step = entry.value;
            final isLast = entry.key == (roadmap['roadmap'] as List).length - 1;
            
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(color: Color(0xFF0052CC), shape: BoxShape.circle),
                        child: Center(child: Text('$index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: const Color(0xFF0052CC).withOpacity(0.3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(step['phase'] ?? 'Phase $index', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            if (step['duration'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(step['duration'], style: const TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold)),
                              ),
                            const SizedBox(height: 12),
                            Text(step['description'] ?? '', style: const TextStyle(color: Colors.black54, height: 1.5)),
                            if (step['keySkills'] != null && (step['keySkills'] as List).isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: (step['keySkills'] as List)
                                      .map((skill) => Chip(label: Text(skill.toString()), backgroundColor: const Color(0xFFE0E7FF)))
                                      .toList(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
