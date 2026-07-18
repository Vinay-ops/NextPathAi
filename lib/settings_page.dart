import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'portal_layout.dart';
import 'core/app_utils.dart';
import 'providers/auth_provider.dart';
import 'providers/career_provider.dart';
import 'widgets/page_footer.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _universityController;
  late TextEditingController _classYearController;
  late TextEditingController _gpaController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final profile = Provider.of<CareerProvider>(context, listen: false).userProfile;
      _emailController = TextEditingController(text: profile['email'] ?? '');
      _phoneController = TextEditingController(text: profile['phone'] ?? '');
      _universityController = TextEditingController(text: profile['university'] ?? '');
      _classYearController = TextEditingController(text: profile['classYear'] ?? '');
      _gpaController = TextEditingController(text: profile['gpa'] ?? '');
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _universityController.dispose();
    _classYearController.dispose();
    _gpaController.dispose();
    super.dispose();
  }

  void _saveProfile(CareerProvider provider) {
    provider.updateProfile({
      'email': _emailController.text,
      'phone': _phoneController.text,
      'university': _universityController.text,
      'classYear': _classYearController.text,
      'gpa': _gpaController.text,
    });
    showAppSnackBar(context, 'Profile saved successfully.');
  }

  void _showEditProfileDialog(CareerProvider provider) {
    final nameController = TextEditingController(text: provider.userProfile['displayName'] ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Display Name', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.updateProfile({'displayName': nameController.text});
              Navigator.pop(ctx);
              showAppSnackBar(context, 'Display name updated.');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog(CareerProvider provider) {
    final instController = TextEditingController();
    final degreeController = TextEditingController();
    final periodController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Academic Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: instController, decoration: const InputDecoration(labelText: 'Institution', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: degreeController, decoration: const InputDecoration(labelText: 'Degree / Program', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: periodController, decoration: const InputDecoration(labelText: 'Period', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (instController.text.isNotEmpty) {
                provider.addAcademicEntry(instController.text, degreeController.text, periodController.text);
                Navigator.pop(ctx);
                showAppSnackBar(context, 'Academic entry added.');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0052CC)),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _shareProfile(CareerProvider provider) {
    final summary = '''
${provider.userProfile['displayName']}
${provider.userProfile['university']}
Class of ${provider.userProfile['classYear']} • GPA ${provider.userProfile['gpa']}
Career Match: ${provider.assessmentResult?['careerMatchScore'] ?? 'N/A'}%
''';
    Clipboard.setData(ClipboardData(text: summary.trim()));
    showAppSnackBar(context, 'Profile summary copied to clipboard.');
  }

  Future<void> _deactivateAccount(AuthProvider auth) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Deactivate Account',
      message: 'Are you sure you want to deactivate your account? You will be signed out.',
      confirmLabel: 'Deactivate',
    );
    if (confirmed && mounted) {
      await auth.signOut();
      if (mounted) context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final provider = Provider.of<CareerProvider>(context);
    final profile = provider.userProfile;
    final displayName = profile['displayName'] ?? (authProvider.user?.displayName ?? 'User');
    final matchScore = provider.assessmentResult?['careerMatchScore'];

    return PortalLayout(
      activeTab: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: const Color(0xFFE0E7FF),
                      child: Text(
                        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF0052CC)),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showEditProfileDialog(provider),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: Color(0xFF0052CC), shape: BoxShape.circle),
                        child: const Icon(Icons.edit, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        profile['university']?.isNotEmpty == true
                            ? '${profile['university']}'
                            : 'Complete your profile to get better recommendations',
                        style: const TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (profile['classYear']?.isNotEmpty == true)
                            _profileTag('Class of ${profile['classYear']}', const Color(0xFFE0E7FF), const Color(0xFF0052CC)),
                          if (profile['classYear']?.isNotEmpty == true) const SizedBox(width: 12),
                          if (profile['gpa']?.isNotEmpty == true)
                            _profileTag('GPA ${profile['gpa']}', const Color(0xFFF3E8FF), const Color(0xFF8A3FFC)),
                          if (profile['gpa']?.isNotEmpty == true) const SizedBox(width: 12),
                          if (matchScore != null)
                            _profileTag('$matchScore% Match', const Color(0xFFDCFCE7), const Color(0xFF166534)),
                        ],
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _showEditProfileDialog(provider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0052CC),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Edit Profile'),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => _shareProfile(provider),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.share_outlined, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _sectionCard(
                      'Academic History',
                      Icons.history,
                      children: provider.academicHistory.isEmpty
                          ? [
                              const Text('No entries yet. Add your academic history.', style: TextStyle(color: Colors.black54)),
                            ]
                          : provider.academicHistory.map((entry) => _historyItem(
                                entry['institution'] ?? '',
                                entry['degree'] ?? '',
                                entry['period'] ?? '',
                              )).toList(),
                      onAction: () => _showAddEntryDialog(provider),
                      action: 'Add Entry',
                    ),
                    const SizedBox(height: 32),
                    _sectionCard(
                      'Assessment History',
                      Icons.analytics_outlined,
                      children: provider.assessmentResult != null
                          ? [
                              Row(
                                children: [
                                  _scoreBox(
                                    'CAREER MATCH',
                                    provider.assessmentResult!['careerMatchScore'] ?? 85,
                                    'Latest assessment',
                                  ),
                                  const SizedBox(width: 24),
                                  _scoreBox(
                                    'CONFIDENCE',
                                    provider.assessmentResult!['confidenceScore'] ?? 80,
                                    'Latest assessment',
                                  ),
                                ],
                              ),
                            ]
                          : [
                              const Text('No assessment taken yet.', style: TextStyle(color: Colors.black54)),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => context.go('/assessment'),
                                child: const Text('Take Assessment', style: TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold)),
                              ),
                            ],
                      onAction: provider.assessmentResult != null
                          ? () async {
                              try {
                                await provider.downloadCareerReportPdf();
                              } catch (e) {
                                if (context.mounted) {
                                  showAppSnackBar(context, provider.errorMessage ?? e.toString(), isError: true);
                                }
                              }
                            }
                          : null,
                      action: 'Download Report',
                      badge: 'AI ENHANCED',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                  children: [
                    _sectionCard(
                      'Certificates',
                      Icons.verified_outlined,
                      children: provider.certificates.isEmpty
                          ? [
                              const Text('No certificates added yet.', style: TextStyle(color: Colors.black54)),
                            ]
                          : provider.certificates.map((c) => _certTile(
                                Icons.verified,
                                c['name'] ?? '',
                                c['issuer'] ?? '',
                              )).toList(),
                    ),
                    const SizedBox(height: 32),
                    _sectionCard(
                      'Saved Careers',
                      Icons.bookmark_border,
                      children: provider.savedCareers.isEmpty
                          ? [
                              const Text('Save careers from your dashboard recommendations.', style: TextStyle(color: Colors.black54)),
                            ]
                          : [
                              ...provider.savedCareers.map((c) => _savedCareer(
                                    c['title'] ?? '',
                                    '${c['matchPercentage'] ?? 85}% Match',
                                    c['futureScope'] ?? '',
                                  )),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () => context.go('/dashboard'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 44),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('View Dashboard'),
                              ),
                            ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.settings, color: Color(0xFF0052CC)),
                    SizedBox(width: 12),
                    Text('Account Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 40),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Personal Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          _inputField('Email Address', _emailController),
                          const SizedBox(height: 20),
                          _inputField('Phone Number', _phoneController),
                          const SizedBox(height: 20),
                          _inputField('University', _universityController),
                          const SizedBox(height: 20),
                          _inputField('Class Year', _classYearController),
                          const SizedBox(height: 20),
                          _inputField('GPA', _gpaController),
                        ],
                      ),
                    ),
                    const SizedBox(width: 60),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Privacy & Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          _switchItem(
                            'Two-Factor Auth',
                            'Enable for extra security',
                            profile['twoFactorAuth'] == true,
                            (v) => provider.updateProfile({'twoFactorAuth': v}),
                          ),
                          const SizedBox(height: 20),
                          _switchItem(
                            'AI Data Usage',
                            'Share data for better insights',
                            profile['aiDataUsage'] == true,
                            (v) => provider.updateProfile({'aiDataUsage': v}),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 60),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Subscription', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF8A3FFC), Color(0xFF9D50FF)]),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Text('PREMIUM PLAN', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                    Spacer(),
                                    Icon(Icons.star, color: Colors.white, size: 16),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Text('Next billing date: Jan\n15, 2025', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: () => showInfoDialog(
                                    context,
                                    title: 'Manage Plan',
                                    message: 'Premium Plan - ₹499/month\n• Unlimited AI features\n• Personalized roadmaps\n• College & scholarship matching\n• Career insights & reports\n\nContact support@nextpath.ai to change your plan.',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF8A3FFC),
                                    minimumSize: const Size(double.infinity, 44),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('Manage Plan'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: provider.isLoadingReport ? null : () => _saveProfile(provider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0052CC),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save All Changes'),
                    ),
                    TextButton(
                      onPressed: () => _deactivateAccount(authProvider),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Deactivate Account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const PageFooter(),
        ],
      ),
    );
  }

  Widget _profileTag(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _sectionCard(
    String title,
    IconData icon, {
    required List<Widget> children,
    String? action,
    String? badge,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: Colors.black45),
                  const SizedBox(width: 12),
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  if (badge != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(4)),
                      child: Text(badge, style: const TextStyle(color: Color(0xFF8A3FFC), fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
              if (action != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(action, style: const TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold, fontSize: 13)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _historyItem(String title, String subtitle, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.school_outlined, size: 20, color: Color(0xFF0052CC)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                Text(time, style: const TextStyle(fontSize: 11, color: Colors.black45)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreBox(String label, int score, String time) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black45, letterSpacing: 0.5)),
                Text('$score%', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0052CC))),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: score / 100, backgroundColor: const Color(0xFFE2E8F0), color: const Color(0xFF0052CC), minHeight: 6),
            ),
            const SizedBox(height: 12),
            Text(time, style: const TextStyle(fontSize: 10, color: Colors.black38)),
          ],
        ),
      ),
    );
  }

  Widget _certTile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: const Color(0xFF8A3FFC), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black45)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedCareer(String title, String match, String info) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
              Text(match, style: const TextStyle(color: Color(0xFF0052CC), fontWeight: FontWeight.bold, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(info, style: const TextStyle(color: Colors.black45, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _switchItem(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text(subtitle, style: const TextStyle(color: Colors.black45, fontSize: 12)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: const Color(0xFF0052CC),
        ),
      ],
    );
  }
}
