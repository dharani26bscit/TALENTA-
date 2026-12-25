import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/showcase_post.dart';
import '../../data/models/student_profile.dart';
import '../../state/talenta_controller.dart';

class RequestToLearnSheet extends StatefulWidget {
  const RequestToLearnSheet({
    super.key,
    required this.post,
    required this.mentor,
  });

  final ShowcasePost post;
  final StudentProfile mentor;

  @override
  State<RequestToLearnSheet> createState() => _RequestToLearnSheetState();
}

class _RequestToLearnSheetState extends State<RequestToLearnSheet> {
  static const List<(String, IconData)> _learningMethods = [
    ('1-on-1 Skill Swap', Icons.swap_horiz_rounded),
    ('Online Video Call', Icons.video_call_rounded),
    ('In-Person Meetup', Icons.location_on_outlined),
    ('Self-Paced Guide', Icons.menu_book_rounded),
  ];

  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  String _selectedMethod = _learningMethods.first.$1;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    TalentaScope.of(context).sendSkillRequest(
      studentId: widget.mentor.id,
      skillTopic: '${widget.post.title} ($_selectedMethod)',
      message: _messageController.text.trim(),
      category: widget.post.category,
    );

    Navigator.of(context).pop(_selectedMethod);
  }

  @override
  Widget build(BuildContext context) {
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
                'Request to Learn',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Send a learning request to ${widget.mentor.name} for "${widget.post.title}".',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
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
                children: _learningMethods.map((entry) {
                  final (label, icon) = entry;
                  final selected = _selectedMethod == label;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      icon,
                      size: 16,
                      color: selected ? Colors.white : scheme.primary,
                    ),
                    label: Text(label),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Message',
                  hintText:
                      'Hi ${widget.mentor.name.split(' ').first}, I would love to learn this skill...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Please write a short message (at least 8 characters).';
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
                    onTap: _submit,
                    child: const SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Send Learning Request',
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
