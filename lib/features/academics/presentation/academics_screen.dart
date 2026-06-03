import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/academics_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class AcademicsScreen extends ConsumerWidget {
  const AcademicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).userModel;
    final repo = ref.watch(academicsRepositoryProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User profile loading...')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Academics & Performance')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: repo.getAcademicSummary(user.uid),
        builder: (context, summarySnapshot) {
          return StreamBuilder(
            stream: repo.getSubjectMarks(user.uid),
            builder: (context, marksSnapshot) {
              if (summarySnapshot.connectionState == ConnectionState.waiting ||
                  marksSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final summaryData =
                  summarySnapshot.data?.data() as Map<String, dynamic>?;
              final cgpa = (summaryData?['cgpa'] ?? 0.0) as double;
              final gpaMap = Map<String, dynamic>.from(
                summaryData?['gpa'] ?? {},
              );

              final subjects = marksSnapshot.data ?? [];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // CGPA card with progress indicators
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              'Cumulative GPA (CGPA)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            LinearProgressIndicator(
                              value: cgpa / 10.0,
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(6),
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${cgpa.toStringAsFixed(2)} / 10.00',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Semester Summary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: gpaMap.entries.map((entry) {
                          return Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Sem ${entry.key}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${entry.value}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Subject Grades & CIE/SEE Marks',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (subjects.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.0),
                          child: Text('No academic records available yet.'),
                        ),
                      )
                    else
                      Column(
                        children: subjects.map((sub) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ExpansionTile(
                              title: Text(
                                sub.subjectName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                'Total Marks: ${sub.totalMarks.toStringAsFixed(1)} | Grade: ${sub.grade}',
                              ),
                              trailing: CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Text(
                                  sub.grade,
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 12.0,
                                  ),
                                  child: Column(
                                    children: [
                                      _buildMarkRow('CIE 1', sub.cie1, 50),
                                      _buildMarkRow('CIE 2', sub.cie2, 50),
                                      _buildMarkRow('CIE 3', sub.cie3, 50),
                                      _buildMarkRow(
                                        'Assignment',
                                        sub.assignment,
                                        10,
                                      ),
                                      _buildMarkRow('Lab Marks', sub.lab, 20),
                                      _buildMarkRow('SEE Marks', sub.see, 100),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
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

  Widget _buildMarkRow(String name, double value, double max) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
          Text(
            '${value.toStringAsFixed(1)} / ${max.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
