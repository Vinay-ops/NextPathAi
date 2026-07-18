import 'package:go_router/go_router.dart';
import '../landing_page.dart';
import '../auth_page.dart';
import '../dashboard_page.dart';
import '../assessment_page.dart';
import '../path_page.dart';
import '../colleges_page.dart';
import '../scholarships_page.dart';
import '../insights_page.dart';
import '../chatbot_page.dart';
import '../resume_page.dart';
import '../interview_page.dart';
import '../settings_page.dart';
import '../providers/auth_provider.dart';

GoRouter createAppRouter(AuthProvider authProvider) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final location = state.matchedLocation;
      const publicRoutes = {'/', '/auth'};

      if (!authProvider.isAuthenticated && !publicRoutes.contains(location)) {
        return '/auth';
      }
      if (authProvider.isAuthenticated && location == '/auth') {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/assessment',
        builder: (context, state) => const AssessmentPage(),
      ),
      GoRoute(
        path: '/path',
        builder: (context, state) => const PathPage(),
      ),
      GoRoute(
        path: '/colleges',
        builder: (context, state) => const CollegesPage(),
      ),
      GoRoute(
        path: '/scholarships',
        builder: (context, state) => const ScholarshipsPage(),
      ),
      GoRoute(
        path: '/insights',
        builder: (context, state) => const InsightsPage(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatbotPage(),
      ),
      GoRoute(
        path: '/resume',
        builder: (context, state) => const ResumePage(),
      ),
      GoRoute(
        path: '/interview',
        builder: (context, state) => const InterviewPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}
