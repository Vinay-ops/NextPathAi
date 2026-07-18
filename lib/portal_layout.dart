import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';

class PortalLayout extends StatelessWidget {
  final Widget child;
  final String activeTab;
  final bool scrollable;

  const PortalLayout({
    super.key,
    required this.child,
    required this.activeTab,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(right: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0052CC), Color(0xFF8A3FFC)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(Icons.navigation, color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'NextPath AI',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _NavItem(
                            icon: Icons.dashboard_outlined,
                            label: 'Dashboard',
                            isActive: activeTab == 'Dashboard',
                            onTap: () => context.go('/dashboard'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.assessment_outlined,
                            label: 'Career Assessment',
                            isActive: activeTab == 'Assessment',
                            onTap: () => context.go('/assessment'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.route_outlined,
                            label: 'Career Path',
                            isActive: activeTab == 'Career Path',
                            onTap: () => context.go('/path'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.school_outlined,
                            label: 'Colleges',
                            isActive: activeTab == 'Colleges',
                            onTap: () => context.go('/colleges'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.card_giftcard_outlined,
                            label: 'Scholarships',
                            isActive: activeTab == 'Scholarships',
                            onTap: () => context.go('/scholarships'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.trending_up_outlined,
                            label: 'Career Insights',
                            isActive: activeTab == 'Career Insights',
                            onTap: () => context.go('/insights'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.chat_outlined,
                            label: 'AI Chat',
                            isActive: activeTab == 'AI Chat',
                            onTap: () => context.go('/chat'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.description_outlined,
                            label: 'Resume Analyzer',
                            isActive: activeTab == 'Resume Analyzer',
                            onTap: () => context.go('/resume'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.record_voice_over_outlined,
                            label: 'Mock Interview',
                            isActive: activeTab == 'Mock Interview',
                            onTap: () => context.go('/interview'),
                          ),
                          const SizedBox(height: 8),
                          _NavItem(
                            icon: Icons.settings_outlined,
                            label: 'Settings',
                            isActive: activeTab == 'Settings',
                            onTap: () => context.go('/settings'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    onTap: () async {
                      await authProvider.signOut();
                      if (context.mounted) {
                        context.go('/');
                      }
                    },
                    leading: const Icon(Icons.logout_outlined, color: Color(0xFF64748B)),
                    title: const Text(
                      'Logout',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    hoverColor: const Color(0xFFF8FAFC),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: scrollable
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: child,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(32),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: child,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: isActive ? const Color(0xFF0052CC) : const Color(0xFF64748B),
        size: 20,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isActive ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
          fontSize: 14,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      tileColor: isActive ? const Color(0xFFE0E7FF) : Colors.transparent,
      hoverColor: const Color(0xFFF8FAFC),
    );
  }
}
