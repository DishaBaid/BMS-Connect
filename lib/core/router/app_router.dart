import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'route_names.dart';
import '../../features/auth/presentation/auth_state_provider.dart';

// Import screens (will create stub views first)
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/pending_approval_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/user_management/presentation/approval_queue_screen.dart';
import '../../features/attendance/presentation/mark_attendance_screen.dart';
import '../../features/attendance/presentation/view_attendance_screen.dart';
import '../../features/academics/presentation/upload_marks_screen.dart';
import '../../features/academics/presentation/academics_screen.dart';
import '../../features/leave_management/presentation/leaves_screen.dart';
import '../../features/leave_management/presentation/apply_leave_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/notices/presentation/notices_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    redirect: (context, state) {
      final status = authState.status;
      final goingToAuth = state.matchedLocation == RouteNames.login || 
                          state.matchedLocation == RouteNames.signup || 
                          state.matchedLocation == RouteNames.resetPassword;

      if (status == AuthStatus.loading) {
        return null; // Stay on current splash/loading route
      }

      if (status == AuthStatus.unauthenticated) {
        return goingToAuth ? null : RouteNames.login;
      }

      if (status == AuthStatus.pendingApproval) {
        return RouteNames.pendingApproval;
      }

      if (status == AuthStatus.authenticated) {
        if (goingToAuth || state.matchedLocation == RouteNames.splash || state.matchedLocation == RouteNames.pendingApproval) {
          // Go to dynamic dashboard according to their role
          final role = authState.userModel?.primaryRole ?? 'student';
          switch (role) {
            case 'student':
              return RouteNames.studentDashboard;
            case 'teacher':
            case 'faculty':
              return RouteNames.teacherDashboard;
            case 'hod':
              return RouteNames.hodDashboard;
            case 'college_admin':
            case 'admin':
            case 'super_admin':
              return RouteNames.adminDashboard;
            default:
              return RouteNames.studentDashboard;
          }
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: RouteNames.pendingApproval,
        builder: (context, state) => const PendingApprovalScreen(),
      ),
      GoRoute(
        path: RouteNames.studentDashboard,
        builder: (context, state) => const DashboardScreen(role: 'student'),
      ),
      GoRoute(
        path: RouteNames.teacherDashboard,
        builder: (context, state) => const DashboardScreen(role: 'teacher'),
      ),
      GoRoute(
        path: RouteNames.hodDashboard,
        builder: (context, state) => const DashboardScreen(role: 'hod'),
      ),
      GoRoute(
        path: RouteNames.adminDashboard,
        builder: (context, state) => const DashboardScreen(role: 'admin'),
      ),
      GoRoute(
        path: RouteNames.approvalQueue,
        builder: (context, state) => const ApprovalQueueScreen(),
      ),
      GoRoute(
        path: RouteNames.markAttendance,
        builder: (context, state) => const MarkAttendanceScreen(),
      ),
      GoRoute(
        path: RouteNames.viewAttendance,
        builder: (context, state) => const ViewAttendanceScreen(),
      ),
      GoRoute(
        path: RouteNames.academics,
        builder: (context, state) => const AcademicsScreen(),
      ),
      GoRoute(
        path: '/upload-marks',
        builder: (context, state) => const UploadMarksScreen(),
      ),
      GoRoute(
        path: RouteNames.leaveList,
        builder: (context, state) => const LeavesScreen(),
      ),
      GoRoute(
        path: RouteNames.leaveApply,
        builder: (context, state) => const ApplyLeaveScreen(),
      ),
      GoRoute(
        path: RouteNames.events,
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: RouteNames.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
    ],
  );
});
