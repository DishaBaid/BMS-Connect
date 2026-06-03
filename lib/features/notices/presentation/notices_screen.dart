import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notices_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).userModel;
    final repo = ref.watch(noticesRepositoryProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User profile loading...')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Circulars & Notices')),
      body: StreamBuilder(
        stream: repo.getNotices(department: user.department),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notices = snapshot.data ?? [];

          if (notices.isEmpty) {
            return const Center(child: Text('No notices found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notices.length,
            itemBuilder: (context, index) {
              final notice = notices[index];
              final isRead = notice.readBy.contains(user.uid);
              final isUrgent = notice.category == 'urgent';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isUrgent
                        ? theme.colorScheme.error.withOpacity(0.5)
                        : theme.colorScheme.outline.withOpacity(0.1),
                    width: isUrgent ? 2 : 1,
                  ),
                ),
                child: ExpansionTile(
                  leading: Icon(
                    isUrgent ? Icons.error_outline : Icons.info_outline,
                    color: isUrgent
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          notice.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isUrgent ? theme.colorScheme.error : null,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    'Category: ${notice.category.toUpperCase()} | By: ${notice.authorName}',
                    style: theme.textTheme.bodySmall,
                  ),
                  onExpansionChanged: (expanded) {
                    if (expanded && !isRead) {
                      repo.markAsRead(notice.id, user.uid);
                    }
                  },
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(notice.content),
                          if (notice.attachments.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text(
                              'Attachments:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            ...notice.attachments.map(
                              (url) => Text(
                                url,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
