import 'package:material_ui/material_ui.dart';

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

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final learningSkills = _learningSkillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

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

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                'Edit Portfolio Profile',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter your name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _headlineController,
                decoration: const InputDecoration(labelText: 'Headline'),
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
                decoration: const InputDecoration(labelText: 'Primary Talent'),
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
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _skillsController,
                decoration: const InputDecoration(
                  labelText: 'Skills Offered (comma-separated)',
                  hintText: 'Flutter, UI/UX, Photography',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _learningSkillsController,
                decoration: const InputDecoration(
                  labelText: 'Skills Learning (comma-separated)',
                  hintText: 'Japanese, Guitar, Pitching',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _save,
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
