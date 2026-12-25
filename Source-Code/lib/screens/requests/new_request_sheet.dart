import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';

class NewRequestSheet extends StatefulWidget {
  const NewRequestSheet({super.key});

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  static const List<(String, IconData)> _methods = [
    ('1-on-1 Skill Swap', Icons.swap_horiz_rounded),
    ('Online Video Call', Icons.video_call_rounded),
    ('In-Person Meetup', Icons.location_on_outlined),
    ('Self-Paced Guide', Icons.menu_book_rounded),
  ];

  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  final _messageController = TextEditingController();

  String? _selectedStudentId;
  TalentCategory _category = TalentCategory.technology;
  String _selectedMethod = _methods.first.$1;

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
      skillTopic: '${_topicController.text.trim()} ($_selectedMethod)',
      message: _messageController.text.trim(),
      category: _category,
    );

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Skill request sent ($_selectedMethod)!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    final students = controller.students;
    _selectedStudentId ??= students.first.id;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 22),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Request a Skill',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ask a campus mentor for a skill swap, walkthrough, or collab session.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedStudentId,
                decoration: const InputDecoration(
                  labelText: 'Ask Mentor',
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
                  labelText: 'Category',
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
                  labelText: 'Skill You Want to Learn',
                  hintText: 'e.g. Conversational French or Flutter State',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a skill name (at least 3 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Preferred Learning Method',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _methods.map((entry) {
                  final (label, icon) = entry;
                  final selected = _selectedMethod == label;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      icon,
                      size: 15,
                      color: selected ? Colors.white : scheme.primary,
                    ),
                    label: Text(label),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : scheme.onSurface,
                    ),
                    selectedColor: scheme.primary,
                    backgroundColor: scheme.surfaceContainerLowest,
                    side: BorderSide(
                      color: selected
                          ? scheme.primary
                          : scheme.outlineVariant.withValues(alpha: 0.8),
                    ),
                    onSelected: (_) => setState(() => _selectedMethod = label),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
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
                    return 'Write a quick message (at least 8 characters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.30),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _send,
                    child: const SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Send Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
