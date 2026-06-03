import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/leave_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class LeavesScreen extends ConsumerWidget {
  const LeavesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).userModel;
    final repo = ref.watch(leaveRepositoryProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User profile loading...')),
      );
    }

    final isStaff =
        user.primaryRole == 'hod' ||
        user.primaryRole == 'college_admin' ||
        user.primaryRole == 'staff';

    return Scaffold(
      appBar: AppBar(title: const Text('Leave Management')),
      body: StreamBuilder(
        stream: isStaff
            ? repo.getPendingLeavesForDept(user.department)
            : repo.getLeavesForStudent(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final leaves = snapshot.data ?? [];

          if (leaves.isEmpty) {
            return const Center(child: Text('No leave applications found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: leaves.length,
            itemBuilder: (context, index) {
              final leave = leaves[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isStaff ? leave.studentName : 'Leave Request',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _buildStatusChip(leave.status, theme),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Duration: ${leave.startDate.day}/${leave.startDate.month}/${leave.startDate.year} to ${leave.endDate.day}/${leave.endDate.month}/${leave.endDate.year}',
                      ),
                      const SizedBox(height: 8),
                      Text('Reason: "${leave.reason}"'),
                      if (leave.reviewerComments != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Review Note: "${leave.reviewerComments}"',
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                      if (isStaff && leave.status == 'pending') ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () => repo.reviewLeave(
                                leaveId: leave.id,
                                studentId: leave.studentId,
                                status: 'rejected',
                                reviewerId: user.uid,
                                comments: 'Rejected by HOD/Admin',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    theme.colorScheme.errorContainer,
                                foregroundColor:
                                    theme.colorScheme.onErrorContainer,
                              ),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => repo.reviewLeave(
                                leaveId: leave.id,
                                studentId: leave.studentId,
                                status: 'approved',
                                reviewerId: user.uid,
                                comments: 'Approved by HOD/Admin',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                foregroundColor:
                                    theme.colorScheme.onPrimaryContainer,
                              ),
                              child: const Text('Approve'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: !isStaff
          ? FloatingActionButton(
              onPressed: () => GoRouter.of(context).push('/leaves/apply'),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildStatusChip(String status, ThemeData theme) {
    Color color;
    Color text;
    switch (status) {
      case 'approved':
        color = Colors.green.shade100;
        text = Colors.green.shade800;
        break;
      case 'rejected':
        color = Colors.red.shade100;
        text = Colors.red.shade800;
        break;
      default:
        color = Colors.amber.shade100;
        text = Colors.amber.shade800;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: text,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}
