import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/attendance_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class ViewAttendanceScreen extends ConsumerWidget {
  const ViewAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).userModel;
    final repo = ref.watch(attendanceRepositoryProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User details not loaded.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Dashboard')),
      body: StreamBuilder(
        stream: repo.getAttendanceForStudent(user.uid),
        builder: (context, presentSnapshot) {
          return StreamBuilder(
            stream: repo.getAbsencesForStudent(user.uid),
            builder: (context, absentSnapshot) {
              if (presentSnapshot.connectionState == ConnectionState.waiting ||
                  absentSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final presents = presentSnapshot.data ?? [];
              final absents = absentSnapshot.data ?? [];
              final totalClasses = presents.length + absents.length;

              final percentage = totalClasses == 0
                  ? 100.0
                  : (presents.length / totalClasses) * 100;

              final belowThreshold = percentage < 85.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Dynamic warning container
                    if (belowThreshold) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: theme.colorScheme.error,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: theme.colorScheme.onErrorContainer,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Attendance below required threshold (85%)',
                                    style: TextStyle(
                                      color: theme.colorScheme.onErrorContainer,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Current average: ${percentage.toStringAsFixed(1)}%. Please maintain attendance to qualify for examinations.',
                                    style: TextStyle(
                                      color: theme.colorScheme.onErrorContainer
                                          .withOpacity(0.9),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Performance Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              'Overall Attendance',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  height: 120,
                                  width: 120,
                                  child: CircularProgressIndicator(
                                    value: percentage / 100,
                                    strokeWidth: 10,
                                    backgroundColor: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    color: belowThreshold
                                        ? theme.colorScheme.error
                                        : theme.colorScheme.primary,
                                  ),
                                ),
                                Text(
                                  '${percentage.toStringAsFixed(0)}%',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: belowThreshold
                                            ? theme.colorScheme.error
                                            : theme.colorScheme.primary,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatDetail(
                                  context,
                                  'Present',
                                  presents.length.toString(),
                                ),
                                _buildStatDetail(
                                  context,
                                  'Absent',
                                  absents.length.toString(),
                                ),
                                _buildStatDetail(
                                  context,
                                  'Total Classes',
                                  totalClasses.toString(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Subject-wise Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSubjectBreakdowns(presents, absents, theme),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatDetail(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectBreakdowns(
    dynamic presents,
    dynamic absents,
    ThemeData theme,
  ) {
    final subjects = [
      'Data Structures',
      'Operating Systems',
      'DBMS',
      'Computer Networks',
    ];

    return Column(
      children: subjects.map((sub) {
        final subPresents = presents.where((e) => e.subject == sub).length;
        final subAbsents = absents.where((e) => e.subject == sub).length;
        final subTotal = subPresents + subAbsents;
        final subPercentage = subTotal == 0
            ? 100.0
            : (subPresents / subTotal) * 100;
        final isSubLow = subPercentage < 85.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sub,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Attended: $subPresents / $subTotal classes',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${subPercentage.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isSubLow
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
