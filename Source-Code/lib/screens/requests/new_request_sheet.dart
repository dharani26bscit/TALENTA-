import 'package:material_ui/material_ui.dart';

import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';

class NewRequestSheet extends StatefulWidget {
  const NewRequestSheet({super.key});

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _messageController = TextEditingController();

  String? _selectedStudentId;
  TalentCategory _category = TalentCategory.design;

  @override
  void dispose() {
    _topicController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final studentId = _selectedStudentId;
    if (studentId == null) return;

    TalentaScope.of(context).sendSkillRequest(
      studentId: studentId,
      skillTopic: _topicController.text,
      message: _messageController.text,
      category: _category,
    );

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Skill-swap request sent!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final students = controller.students;
    _selectedStudentId ??= students.first.id;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'New Skill Request',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ask a campus creator for a skill swap, review, or collab session.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedStudentId,
                decoration: const InputDecoration(
                  labelText: 'Send To',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                items: students.map((student) {
                  return DropdownMenuItem<String>(
                    value: student.id,
                    child: Text(
                      '${student.name} · ${student.primaryCategory.label}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStudentId = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TalentCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Skill Area',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: TalentCategory.selectable.map((cat) {
                  return DropdownMenuItem<TalentCategory>(
                    value: cat,
                    child: Text(cat.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _topicController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Skill / Topic',
                  hintText: 'e.g. Figma Prototyping Swap',
                  prefixIcon: Icon(Icons.auto_awesome_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a short topic (at least 3 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'Share what you want to learn or offer in return...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Write a quick note (at least 8 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _send,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Send Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
