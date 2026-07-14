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

    final canCreate = user.primaryRole == 'teacher' ||
        user.primaryRole == 'hod' ||
        user.primaryRole == 'admin' ||
        user.primaryRole == 'super_admin';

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
      floatingActionButton: canCreate
          ? FloatingActionButton(
              onPressed: () => _showCreateNoticeDialog(
                context,
                ref,
                user.name,
                user.department,
              ),
              tooltip: 'Create Notice',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showCreateNoticeDialog(
    BuildContext context,
    WidgetRef ref,
    String authorName,
    String defaultDept,
  ) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String selectedCategory = 'Academic';
    String? selectedDept = defaultDept;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create New Notice'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: contentController,
                      decoration: const InputDecoration(labelText: 'Content'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ['Academic', 'Event', 'Urgent'].map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: selectedDept,
                      decoration: const InputDecoration(labelText: 'Department Filter'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All/General')),
                        ...['CSE', 'ISE', 'ECE', 'MECH'].map((dept) {
                          return DropdownMenuItem(value: dept, child: Text(dept));
                        }),
                      ],
                      onChanged: (val) {
                        setState(() => selectedDept = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        contentController.text.trim().isEmpty) {
                      return;
                    }
                    try {
                      await ref.read(noticesRepositoryProvider).createNotice(
                            title: titleController.text.trim(),
                            content: contentController.text.trim(),
                            category: selectedCategory.toLowerCase(),
                            department: selectedDept,
                            authorName: authorName,
                          );
                      if (context.mounted) Navigator.pop(context);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error creating notice: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Publish'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
