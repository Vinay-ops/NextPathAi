import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'portal_layout.dart';
import 'providers/auth_provider.dart';
import 'core/app_utils.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CareerProvider>(context, listen: false);
      if (provider.dailyTip == null && !provider.isLoadingDailyTip) {
        provider.fetchDailyTip();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final careerProvider = Provider.of<CareerProvider>(context);

    return PortalLayout(
      activeTab: 'Dashboard',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(authProvider: authProvider, careerProvider: careerProvider),
          const SizedBox(height: 24),
          DailyTipCard(careerProvider: careerProvider),
          const SizedBox(height: 24),
          QuickActionsRow(),
          const SizedBox(height: 32),
          const TopRow(),
          const SizedBox(height: 32),
          if (careerProvider.recommendationResult != null &&
              careerProvider.recommendationResult!['recommendations'] != null)
            RecommendedCareers(
              recommendations: careerProvider.recommendationResult!['recommendations'] as List,
            ),
          const SizedBox(height: 32),
          const MiddleRow(),
          const SizedBox(height: 32),
          const MilestoneTracker(),
          const SizedBox(height: 60),
          const PageFooter(),
        ],
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  final AuthProvider authProvider;
  final CareerProvider careerProvider;

  const DashboardHeader({super.key, required this.authProvider, required this.careerProvider});

  @override
  Widget build(BuildContext context) {
    final userName = careerProvider.userProfile['displayName'] ??
        (authProvider.user?.displayName ?? 'User');

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, $userName!',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your AI guide is ready to help you navigate your career path.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
          ],
        ),
        Row(
          children: [
            if (careerProvider.assessmentResult != null)
              OutlinedButton.icon(
                onPressed: careerProvider.isLoadingReport
                    ? null
                    : () async {
                        try {
                          await careerProvider.downloadCareerReportPdf();
                        } catch (e) {
                          if (context.mounted) {
                            showAppSnackBar(context, careerProvider.errorMessage ?? e.toString(), isError: true);
                          }
                        }
                      },
                icon: careerProvider.isLoadingReport
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.download, size: 18),
                label: const Text('Career Report'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0052CC),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF8A3FFC).withValues(alpha: 0.1)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFF8A3FFC), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'AI Powered',
                    style: TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DailyTipCard extends StatelessWidget {
  final CareerProvider careerProvider;

  const DailyTipCard({super.key, required this.careerProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0052CC), Color(0xFF8A3FFC)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.white, size: 32),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Daily Career Tip',
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    if (careerProvider.dailyTip?['category'] != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          careerProvider.dailyTip!['category'],
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                if (careerProvider.isLoadingDailyTip)
                  const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                else
                  Text(
                    careerProvider.dailyTip?['tip'] ?? 'Take your career assessment to get personalized daily tips!',
                    style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
                  ),
                if (careerProvider.dailyTip?['actionItem'] != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Action: ${careerProvider.dailyTip!['actionItem']}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: careerProvider.isLoadingDailyTip
                ? null
                : () async {
                    try {
                      await careerProvider.fetchDailyTip();
                    } catch (e) {
                      if (context.mounted) {
                        showAppSnackBar(context, careerProvider.errorMessage ?? e.toString(), isError: true);
                      }
                    }
                  },
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh tip',
          ),
        ],
      ),
    );
  }
}

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _actionChip(context, Icons.assessment_outlined, 'Assessment', '/assessment'),
        _actionChip(context, Icons.route_outlined, 'Career Path', '/path'),
        _actionChip(context, Icons.school_outlined, 'Colleges', '/colleges'),
        _actionChip(context, Icons.trending_up_outlined, 'Insights', '/insights'),
        _actionChip(context, Icons.description_outlined, 'Resume', '/resume'),
        _actionChip(context, Icons.record_voice_over_outlined, 'Interview', '/interview'),
        _actionChip(context, Icons.chat_outlined, 'AI Chat', '/chat'),
      ],
    );
  }

  Widget _actionChip(BuildContext context, IconData icon, String label, String route) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: const Color(0xFF0052CC)),
      label: Text(label),
      onPressed: () => context.go(route),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFE2E8F0)),
    );
  }
}

class TopRow extends StatelessWidget {
  const TopRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: CareerFitCard()),
        SizedBox(width: 24),
        Expanded(flex: 1, child: SkillSuggestionsCard()),
      ],
    );
  }
}

class CareerFitCard extends StatelessWidget {
  const CareerFitCard({super.key});

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);
    final assessment = careerProvider.assessmentResult;
    final recommendations = careerProvider.recommendationResult?['recommendations'] as List?;

    if (assessment == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            const Icon(Icons.psychology_outlined, size: 48, color: Color(0xFF0052CC)),
            const SizedBox(height: 16),
            const Text('Take Your Career Assessment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Discover careers that match your strengths and interests.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/assessment'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC)),
              child: const Text('Start Assessment', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: (assessment['careerMatchScore'] ?? 85) / 100,
                  strokeWidth: 12,
                  backgroundColor: const Color(0xFFF1F5F9),
                  color: const Color(0xFF0052CC),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${assessment['careerMatchScore'] ?? 85}%',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF0052CC)),
                  ),
                  const Text('CAREER FIT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black45)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 40),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recommendations != null && recommendations.isNotEmpty ? recommendations[0]['title'] : 'Top Career Match',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  assessment['personalitySummary'] ?? 'Your background and interests make you a great fit for this career path.',
                  style: const TextStyle(color: Colors.black54, fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _badge('Top Match', const Color(0xFFE0E7FF), const Color(0xFF0052CC)),
                    const SizedBox(width: 8),
                    if (recommendations != null && recommendations.isNotEmpty && recommendations[0]['industryDemand'] != null)
                      _badge(recommendations[0]['industryDemand'], const Color(0xFFF3E8FF), const Color(0xFF8A3FFC)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _badge(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class SkillSuggestionsCard extends StatelessWidget {
  const SkillSuggestionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);
    final skills = careerProvider.suggestedSkills;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: const Border(left: BorderSide(color: Color(0xFF8A3FFC), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SKILL SUGGESTIONS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black45)),
              Icon(Icons.auto_graph, size: 18, color: Color(0xFF8A3FFC)),
            ],
          ),
          const SizedBox(height: 20),
          ...skills.asMap().entries.map((entry) {
            return _skillItem(Icons.star_outline, entry.value, '+${15 - entry.key * 3}% Match');
          }),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => context.go('/path'),
              child: const Text('Explore all skills', style: TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillItem(IconData icon, String title, String match) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0052CC)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Text(match, style: const TextStyle(color: Color(0xFF8A3FFC), fontWeight: FontWeight.bold, fontSize: 11)),
        ],
      ),
    );
  }
}

class MiddleRow extends StatelessWidget {
  const MiddleRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 1, child: SizedBox()),
        SizedBox(width: 24),
        Expanded(flex: 2, child: LearningPath()),
      ],
    );
  }
}

class RecommendedCareers extends StatelessWidget {
  final List recommendations;

  const RecommendedCareers({super.key, required this.recommendations});

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recommended Careers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ...recommendations.asMap().entries.map((entry) {
            final index = entry.key;
            final rec = entry.value;
            final title = rec['title'] ?? 'Career $index';
            final isSaved = careerProvider.isCareerSaved(title);
            return _careerItem(
              context,
              index == 0 ? Icons.palette_outlined : Icons.person_search_outlined,
              title,
              rec['futureScope'] ?? 'Future scope description',
              '${rec['matchPercentage'] ?? 85}%',
              rec,
              isSaved,
            );
          }),
        ],
      ),
    );
  }

  Widget _careerItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String match,
    Map<String, dynamic> rec,
    bool isSaved,
  ) {
    final provider = Provider.of<CareerProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF0052CC), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              if (isSaved) {
                provider.removeSavedCareer(title);
                showAppSnackBar(context, 'Removed from saved careers.');
              } else {
                provider.saveCareer(rec);
                showAppSnackBar(context, 'Career saved!');
              }
            },
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: const Color(0xFF0052CC)),
            tooltip: isSaved ? 'Unsave' : 'Save career',
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(match, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0052CC))),
              const Text('MATCH', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black38)),
            ],
          ),
        ],
      ),
    );
  }
}

class LearningPath extends StatelessWidget {
  const LearningPath({super.key});

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);
    final courses = careerProvider.courseRecommendations?['courses'] as List?;
    final roadmap = careerProvider.roadmap?['roadmap'] as List?;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Learning Path', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => context.go('/path'),
                child: const Text('View Full Path', style: TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (courses != null && courses.isNotEmpty)
            Row(
              children: courses.take(2).map((course) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: CourseCard(
                      title: course['title'] ?? 'Course',
                      subtitle: course['description'] ?? '',
                      duration: course['duration'] ?? '',
                      platform: course['platform'] ?? '',
                      isRecommended: course['isFree'] == true,
                      url: course['url'] as String?,
                    ),
                  ),
                );
              }).toList(),
            )
          else if (roadmap != null && roadmap.isNotEmpty)
            ...roadmap.take(2).map((step) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Color(0xFF0052CC)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(step['phase'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(step['duration'] ?? '', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ))
          else
            Column(
              children: [
                const Text('Generate a personalized learning path for your target career.', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/path'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC)),
                  child: const Text('Create Learning Path', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String duration;
  final String platform;
  final bool isRecommended;
  final String? url;

  const CourseCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.platform,
    this.isRecommended = false,
    this.url,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: url != null && url!.isNotEmpty
          ? () => openExternalUrl(url!)
          : () => context.go('/path'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isRecommended)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF8A3FFC), borderRadius: BorderRadius.circular(4)),
                child: const Text('Free', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('$duration • $platform', style: const TextStyle(fontSize: 10, color: Colors.black45)),
                const Spacer(),
                const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF0052CC)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MilestoneTracker extends StatelessWidget {
  const MilestoneTracker({super.key});

  @override
  Widget build(BuildContext context) {
    final careerProvider = Provider.of<CareerProvider>(context);
    final hasAssessment = careerProvider.assessmentResult != null;
    final hasRoadmap = careerProvider.roadmap != null;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Milestone Tracker', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Complete steps towards your career goal.', style: TextStyle(color: Colors.black54, fontSize: 14)),
                ],
              ),
              TextButton(
                onPressed: () => context.go('/path'),
                child: const Text('Edit Goals', style: TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              _milestoneStep('Profile Setup', 'Completed', isCompleted: true),
              _milestoneLine(true),
              _milestoneStep('Assessment', hasAssessment ? 'Completed' : 'Pending', isCompleted: hasAssessment, isActive: !hasAssessment),
              _milestoneLine(hasAssessment),
              _milestoneStep('Learning Path', hasRoadmap ? 'Completed' : 'Pending', isCompleted: hasRoadmap, isActive: hasAssessment && !hasRoadmap),
              _milestoneLine(hasRoadmap),
              _milestoneStep('Apply', 'Next Step', isFuture: !hasRoadmap),
            ],
          ),
        ],
      ),
    );
  }

  Widget _milestoneStep(String title, String status, {bool isCompleted = false, bool isActive = false, bool isFuture = false}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted || isActive ? const Color(0xFF8A3FFC) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: isFuture ? const Color(0xFFE2E8F0) : const Color(0xFF8A3FFC), width: 2),
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : Text('', style: TextStyle(color: isActive ? Colors.white : Colors.black26, fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(fontSize: 10, color: isActive ? const Color(0xFF8A3FFC) : Colors.black38, fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _milestoneLine(bool isCompleted) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: Divider(color: isCompleted ? const Color(0xFF8A3FFC) : const Color(0xFFF1F5F9), thickness: 2),
      ),
    );
  }
}
