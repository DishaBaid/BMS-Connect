import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_repository.dart';
import '../../auth/presentation/auth_state_provider.dart';

class RequestRoleSheet extends ConsumerStatefulWidget {
  const RequestRoleSheet({super.key});

  @override
  ConsumerState<RequestRoleSheet> createState() => _RequestRoleSheetState();
}

class _RequestRoleSheetState extends ConsumerState<RequestRoleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _justificationController = TextEditingController();
  String _selectedRole = 'event_coordinator';

  final List<Map<String, String>> _customRoles = [
    {'value': 'event_coordinator', 'label': 'Event Coordinator'},
    {'value': 'club_president', 'label': 'Club President'},
    {'value': 'placement_coordinator', 'label': 'Placement Coordinator'},
    {'value': 'research_mentor', 'label': 'Research Mentor'},
    {
      'value': 'department_representative',
      'label': 'Department Representative',
    },
    {'value': 'lab_assistant', 'label': 'Lab Assistant'},
  ];

  @override
  void dispose() {
    _justificationController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final user = ref.read(authStateProvider).userModel!;
      await ref
          .read(adminRepositoryProvider)
          .submitRoleRequest(
            userId: user.uid,
            userName: user.name,
            role: _selectedRole,
            justification: _justificationController.text.trim(),
          );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Custom role request submitted for verification.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Request Custom Role',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Select Target Role',
                prefixIcon: Icon(Icons.security_outlined),
              ),
              items: _customRoles
                  .map(
                    (role) => DropdownMenuItem(
                      value: role['value'],
                      child: Text(role['label']!),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedRole = val);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _justificationController,
              decoration: const InputDecoration(
                labelText: 'Why do you need this role?',
                prefixIcon: Icon(Icons.edit_note_outlined),
              ),
              maxLines: 3,
              validator: (value) => value == null || value.isEmpty
                  ? 'Please supply a justification'
                  : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Submit Request',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
