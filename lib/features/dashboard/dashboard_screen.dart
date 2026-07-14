import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/presentation/auth_state_provider.dart';
import '../user_management/presentation/request_role_sheet.dart';
import '../notifications/data/notifications_repository.dart';
import 'dev_data_seeder.dart';

class DashboardScreen extends ConsumerWidget {
  final String role;
  const DashboardScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    final displayRole = authState.userModel?.primaryRole ?? role;

    return Scaffold(
      appBar: AppBar(
        title: Text('${displayRole.toUpperCase()} Dashboard'),
        actions: [
          // Dynamic Notification Badge
          StreamBuilder<int>(
            stream: ref
                .watch(notificationsRepositoryProvider)
                .getUnreadCount(authState.userModel?.uid ?? ''),
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              return Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => GoRouter.of(context).push('/notifications'),
                ),
              );
            },
          ),
          if (displayRole == 'admin' || displayRole == 'super_admin')
            IconButton(
              icon: const Icon(Icons.storage_rounded),
              tooltip: 'Seed Demo Data',
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Seeding demo database...')),
                  );
                  await DevDataSeeder.seedDemoData();
                  if (context.mounted) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Demo data seeded successfully!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Seeding failed: $e')),
                    );
                  }
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        (authState.userModel?.name ?? 'U')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${authState.userModel?.name ?? "User"}!',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dept: ${authState.userModel?.department ?? "N/A"} | Role: ${displayRole.toUpperCase()}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer
                                  .withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildGridActions(context, theme, displayRole),
          ],
        ),
      ),
    );
  }

  Widget _buildGridActions(BuildContext context, ThemeData theme, String displayRole) {
    // Basic dynamic action menus
    final actions = <_ActionItem>[];

    if (displayRole == 'student') {
      actions.addAll([
        _ActionItem(
          Icons.calendar_month_outlined,
          'Attendance',
          () => GoRouter.of(context).push('/view-attendance'),
        ),
        _ActionItem(
          Icons.analytics_outlined,
          'Academics',
          () => GoRouter.of(context).push('/academics'),
        ),
        _ActionItem(
          Icons.article_outlined,
          'Apply Leave',
          () => GoRouter.of(context).push('/leaves'),
        ),
        _ActionItem(
          Icons.event_note,
          'Events',
          () => GoRouter.of(context).push('/events'),
        ),
        _ActionItem(Icons.security_outlined, 'Request Role', () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (context) => const RequestRoleSheet(),
          );
        }),
      ]);
    } else if (displayRole == 'teacher' || displayRole == 'faculty' || displayRole == 'staff') {
      actions.addAll([
        _ActionItem(
          Icons.edit_calendar_rounded,
          'Mark Attendance',
          () => GoRouter.of(context).push('/mark-attendance'),
        ),
        _ActionItem(
          Icons.grade_rounded,
          'Upload Marks',
          () => GoRouter.of(context).push('/upload-marks'),
        ),
        _ActionItem(
          Icons.campaign_rounded,
          'Circular Notices',
          () => GoRouter.of(context).push('/notices'),
        ),
        _ActionItem(
          Icons.event_note_outlined,
          'Manage Events',
          () => GoRouter.of(context).push('/events'),
        ),
        _ActionItem(Icons.security_outlined, 'Request Role', () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (context) => const RequestRoleSheet(),
          );
        }),
      ]);
    } else if (displayRole == 'hod') {
      actions.addAll([
        _ActionItem(
          Icons.bar_chart_rounded,
          'Dept Attendance',
          () => GoRouter.of(context).push('/view-attendance'),
        ),
        _ActionItem(
          Icons.verified_user_rounded,
          'Role Approvals',
          () => GoRouter.of(context).push('/approvals'),
        ),
        _ActionItem(
          Icons.task_alt_rounded,
          'Leave Approvals',
          () => GoRouter.of(context).push('/leaves'),
        ),
        _ActionItem(
          Icons.campaign_rounded,
          'Circular Notices',
          () => GoRouter.of(context).push('/notices'),
        ),
        _ActionItem(
          Icons.event_note_outlined,
          'Manage Events',
          () => GoRouter.of(context).push('/events'),
        ),
      ]);
    } else {
      // Admin / Super Admin
      actions.addAll([
        _ActionItem(
          Icons.people_outline_rounded,
          'User Approval Queue',
          () => GoRouter.of(context).push('/approvals'),
        ),
        _ActionItem(
          Icons.campaign_rounded,
          'Circular Notices',
          () => GoRouter.of(context).push('/notices'),
        ),
        _ActionItem(
          Icons.event_note_outlined,
          'Manage Events',
          () => GoRouter.of(context).push('/events'),
        ),
        _ActionItem(
          Icons.manage_accounts_rounded,
          'Role Manager',
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Role Manager is loaded: Hidden Super Admin roles (Super Admin) are excluded from this management deck. Bypassing approvals enabled.',
                ),
              ),
            );
          },
        ),
        _ActionItem(
          Icons.admin_panel_settings_rounded,
          'System Settings',
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'System Settings Module: Configured options resolved (Multi-college SaaS structures enabled).',
                ),
              ),
            );
          },
        ),
        _ActionItem(
          Icons.analytics_rounded,
          'Audit Logs',
          () => GoRouter.of(context).push('/analytics'),
        ),
      ]);
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final item = actions[index];
        return Card(
          elevation: 0,
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, size: 32, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  _ActionItem(this.icon, this.title, this.onTap);
}
