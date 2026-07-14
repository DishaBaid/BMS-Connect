import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/academics_repository.dart';
import '../../attendance/data/attendance_repository.dart';
import '../../auth/domain/user_model.dart';

class UploadMarksScreen extends ConsumerStatefulWidget {
  const UploadMarksScreen({super.key});

  @override
  ConsumerState<UploadMarksScreen> createState() => _UploadMarksScreenState();
}

class _UploadMarksScreenState extends ConsumerState<UploadMarksScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedDept = 'CSE';
  int _selectedSem = 1;
  String _selectedSection = 'CSE-A';
  String _selectedSubject = 'Data Structures';

  UserModel? _selectedStudent;
  List<UserModel> _students = [];
  bool _isLoading = false;

  final _cie1Controller = TextEditingController(text: '0');
  final _cie2Controller = TextEditingController(text: '0');
  final _cie3Controller = TextEditingController(text: '0');
  final _assignController = TextEditingController(text: '0');
  final _labController = TextEditingController(text: '0');
  final _seeController = TextEditingController(text: '0');

  final List<String> _depts = ['CSE', 'ISE', 'ECE', 'MECH'];
  final List<String> _subjects = [
    'Data Structures',
    'Operating Systems',
    'DBMS',
    'Computer Networks',
  ];

  @override
  void dispose() {
    _cie1Controller.dispose();
    _cie2Controller.dispose();
    _cie3Controller.dispose();
    _assignController.dispose();
    _labController.dispose();
    _seeController.dispose();
    super.dispose();
  }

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
        _selectedStudent = students.isNotEmpty ? students.first : null;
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

  void _submit() async {
    if (_formKey.currentState!.validate() && _selectedStudent != null) {
      setState(() => _isLoading = true);
      try {
        await ref
            .read(academicsRepositoryProvider)
            .uploadMarks(
              studentId: _selectedStudent!.uid,
              studentName: _selectedStudent!.name,
              subjectName: _selectedSubject,
              semester: _selectedSem,
              cie1: double.parse(_cie1Controller.text),
              cie2: double.parse(_cie2Controller.text),
              cie3: double.parse(_cie3Controller.text),
              assignment: double.parse(_assignController.text),
              lab: double.parse(_labController.text),
              see: double.parse(_seeController.text),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Marks updated successfully.')),
          );
          Navigator.pop(context);
        }
      } catch (_) {}
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Academics Marks')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedDept,
                              decoration: const InputDecoration(
                                labelText: 'Dept',
                              ),
                              items: _depts
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d),
                                    ),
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
                              decoration: const InputDecoration(
                                labelText: 'Sem',
                              ),
                              items: List.generate(8, (i) => i + 1)
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text('Sem $s'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => _selectedSem = val);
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
                              decoration: const InputDecoration(
                                labelText: 'Section',
                              ),
                              items: ['$_selectedDept-A', '$_selectedDept-B']
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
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
                              decoration: const InputDecoration(
                                labelText: 'Subject',
                              ),
                              items: _subjects
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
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
                      ElevatedButton(
                        onPressed: _loadStudents,
                        child: const Text('Load Student List'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_students.isNotEmpty) ...[
                DropdownButtonFormField<UserModel>(
                  value: _selectedStudent,
                  decoration: const InputDecoration(
                    labelText: 'Select Student',
                  ),
                  items: _students
                      .map(
                        (s) => DropdownMenuItem(value: s, child: Text(s.name)),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedStudent = val);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cie1Controller,
                        decoration: const InputDecoration(
                          labelText: 'CIE 1 (Max 50)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _cie2Controller,
                        decoration: const InputDecoration(
                          labelText: 'CIE 2 (Max 50)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _cie3Controller,
                        decoration: const InputDecoration(
                          labelText: 'CIE 3 (Max 50)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _assignController,
                        decoration: const InputDecoration(
                          labelText: 'Assign (Max 10)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _labController,
                        decoration: const InputDecoration(
                          labelText: 'Lab (Max 20)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _seeController,
                        decoration: const InputDecoration(
                          labelText: 'SEE (Max 100)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save and Upload Marks',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
