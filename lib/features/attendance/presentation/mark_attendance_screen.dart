import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/attendance_repository.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_state_provider.dart';

class MarkAttendanceScreen extends ConsumerStatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  ConsumerState<MarkAttendanceScreen> createState() =>
      _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends ConsumerState<MarkAttendanceScreen> {
  String _selectedDept = 'CSE';
  int _selectedSem = 1;
  String _selectedSection = 'CSE-A';
  String _selectedSubject = 'Data Structures';

  final List<String> _depts = ['CSE', 'ISE', 'ECE', 'MECH'];
  final List<String> _subjects = [
    'Data Structures',
    'Operating Systems',
    'DBMS',
    'Computer Networks',
  ];

  List<UserModel> _students = [];
  final Set<String> _presentStudentIds = {};
  bool _isLoading = false;
  bool _isSearching = false;
  String _searchQuery = '';

  void _loadStudents() async {
    setState(() => _isLoading = true);
    try {
      final students = await ref
          .read(attendanceRepositoryProvider)
          .getStudentsByClass(
            department: _selectedDept,
            semester: _selectedSem,
            section: _selectedSection,
          );
      setState(() {
        _students = students;
        // Default all to present initially
        _presentStudentIds.clear();
        _presentStudentIds.addAll(students.map((e) => e.uid));
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading students: $e')),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  void _markAllPresent() {
    setState(() {
      _presentStudentIds.addAll(_students.map((e) => e.uid));
    });
  }

  void _submitAttendance() async {
    if (_students.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final teacherId = ref.read(authStateProvider).userModel?.uid ?? '';
      final absentIds = _students
          .map((e) => e.uid)
          .where((uid) => !_presentStudentIds.contains(uid))
          .toList();

      await ref
          .read(attendanceRepositoryProvider)
          .submitAttendance(
            department: _selectedDept,
            semester: _selectedSem,
            section: _selectedSection,
            subject: _selectedSubject,
            teacherId: teacherId,
            presentStudentIds: _presentStudentIds.toList(),
            absentStudentIds: absentIds,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance successfully submitted and recorded.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredStudents = _students
        .where((s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search students...',
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : const Text('Mark Attendance'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                _searchQuery = '';
              });
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Panel
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedDept,
                        decoration: const InputDecoration(labelText: 'Dept'),
                        items: _depts
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedDept = val;
                              _selectedSection = '$val-A';
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedSem,
                        decoration: const InputDecoration(labelText: 'Sem'),
                        items: List.generate(8, (i) => i + 1)
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text('Sem $s'),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedSem = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSection,
                        decoration: const InputDecoration(labelText: 'Section'),
                        items: ['$_selectedDept-A', '$_selectedDept-B']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedSection = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject,
                        decoration: const InputDecoration(labelText: 'Subject'),
                        items: _subjects
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedSubject = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loadStudents,
                        child: const Text('Load Student List'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _students.isEmpty ? null : _markAllPresent,
                      child: const Text('Mark All Present'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Student List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                ? const Center(child: Text('Please load a class list first.'))
                : ListView.builder(
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      final isPresent = _presentStudentIds.contains(
                        student.uid,
                      );
                      return CheckboxListTile(
                        title: Text(student.name),
                        subtitle: Text(
                          'USN: BMSCE-CSE-${student.uid.substring(0, 4).toUpperCase()}',
                        ),
                        value: isPresent,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _presentStudentIds.add(student.uid);
                            } else {
                              _presentStudentIds.remove(student.uid);
                            }
                          });
                        },
                      );
                    },
                  ),
          ),
          if (_students.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: _submitAttendance,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Submit Attendance Record',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
