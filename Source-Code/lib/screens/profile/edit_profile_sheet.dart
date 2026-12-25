import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _headlineController;
  late final TextEditingController _departmentController;
  late final TextEditingController _yearController;
  late final TextEditingController _bioController;
  late final TextEditingController _skillsController;
  late final TextEditingController _learningSkillsController;
  late TalentCategory _primaryCategory;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final user = TalentaScope.of(context).currentUser;
    _nameController = TextEditingController(text: user.name);
    _headlineController = TextEditingController(text: user.headline);
    _departmentController = TextEditingController(text: user.department);
    _yearController = TextEditingController(text: user.year);
    _bioController = TextEditingController(text: user.bio);
    _skillsController = TextEditingController(text: user.skills.join(', '));
    _learningSkillsController = TextEditingController(
      text: user.learningSkills.join(', '),
    );
    _primaryCategory = user.primaryCategory;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _headlineController.dispose();
    _departmentController.dispose();
    _yearController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    _learningSkillsController.dispose();
    super.dispose();
  }

  List<String> _parseList(TextEditingController controller) {
    final seen = <String>{};
    final result = <String>[];
    for (final raw in controller.text.split(',')) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      if (seen.add(trimmed.toLowerCase())) {
        result.add(trimmed);
      }
    }
    return result;
  }

  void _removeSkill(TextEditingController controller, String skillToRemove) {
    final updated = _parseList(controller)
      ..removeWhere((s) => s.toLowerCase() == skillToRemove.toLowerCase());
    setState(() {
      controller.text = updated.join(', ');
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final skills = _parseList(_skillsController);
    final learningSkills = _parseList(_learningSkillsController);

    TalentaScope.of(context).updateCurrentUser(
      name: _nameController.text,
      headline: _headlineController.text,
      department: _departmentController.text,
      year: _yearController.text,
      bio: _bioController.text,
      skills: skills,
      learningSkills: learningSkills,
      primaryCategory: _primaryCategory,
    );

    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated and saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final offeredPreview = _parseList(_skillsController);
    final learningPreview = _parseList(_learningSkillsController);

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
                'Edit Profile',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Update your name, bio, skills offered, and skills you are learning.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => value == null || value.trim().length < 2
                    ? 'Please enter at least 2 characters.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _headlineController,
                decoration: const InputDecoration(
                  labelText: 'Headline',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _departmentController,
                      decoration: const InputDecoration(labelText: 'Department'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _yearController,
                      decoration: const InputDecoration(labelText: 'Year'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TalentCategory>(
                initialValue: _primaryCategory,
                decoration: const InputDecoration(
                  labelText: 'Primary Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: TalentCategory.selectable.map((category) {
                  return DropdownMenuItem<TalentCategory>(
                    value: category,
                    child: Text(category.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _primaryCategory = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Share a short intro about your skills and interests...',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().length < 5
                    ? 'Please enter a short bio (at least 5 characters).'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _skillsController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Skills Offered (comma-separated)',
                  hintText: 'Flutter, UI/UX, Photography',
                  prefixIcon: Icon(Icons.auto_awesome_outlined),
                ),
              ),
              if (offeredPreview.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: offeredPreview.map((skill) {
                    return InputChip(
                      label: Text(skill),
                      backgroundColor: scheme.primaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                      onDeleted: () => _removeSkill(_skillsController, skill),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                controller: _learningSkillsController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Skills Learning (comma-separated)',
                  hintText: 'Japanese, Guitar, Pitching',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
              ),
              if (learningPreview.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: learningPreview.map((skill) {
                    return InputChip(
                      label: Text(skill),
                      backgroundColor: scheme.secondaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.secondary,
                      ),
                      onDeleted: () =>
                          _removeSkill(_learningSkillsController, skill),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 20),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _save,
                    child: const SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Save Changes',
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
