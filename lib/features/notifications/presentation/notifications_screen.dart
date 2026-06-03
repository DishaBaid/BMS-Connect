import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notifications_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).userModel;
    final repo = ref.watch(notificationsRepositoryProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User profile loading...')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_chat_read),
            tooltip: 'Mark all as read',
            onPressed: () => repo.markAllAsRead(user.uid),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: repo.getNotifications(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];

          if (list.isEmpty) {
            return const Center(child: Text('No notifications received yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              return Card(
                color: item.isRead
                    ? null
                    : theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getIconBgColor(item.type, theme),
                    child: Icon(
                      _getIcon(item.type),
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(item.message),
                  trailing: !item.isRead
                      ? IconButton(
                          icon: const Icon(
                            Icons.circle,
                            size: 12,
                            color: Colors.blue,
                          ),
                          onPressed: () => repo.markAsRead(item.id),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'attendance':
        return Icons.calendar_month_outlined;
      case 'marks':
        return Icons.grade_outlined;
      case 'leave':
        return Icons.sick_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _getIconBgColor(String type, ThemeData theme) {
    return theme.colorScheme.primaryContainer;
  }
}
