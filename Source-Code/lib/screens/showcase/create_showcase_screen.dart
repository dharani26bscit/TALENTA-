import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/gradient_banner.dart';

class CreateShowcaseScreen extends StatefulWidget {
  const CreateShowcaseScreen({
    super.key,
    this.isEmbeddedTab = false,
    this.onPublished,
  });

  final bool isEmbeddedTab;
  final VoidCallback? onPublished;

  @override
  State<CreateShowcaseScreen> createState() => _CreateShowcaseScreenState();
}

class _CreateShowcaseScreenState extends State<CreateShowcaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  final _linkController = TextEditingController();

  TalentCategory _category = TalentCategory.development;
  int _accentIndex = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _publish() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final controller = TalentaScope.of(context);
    controller.addShowcasePost(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _category,
      tags: tags,
      accentIndex: _accentIndex,
      projectLink: _linkController.text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your showcase is live on Talenta!')),
    );

    if (widget.isEmbeddedTab) {
      _formKey.currentState?.reset();
      _titleController.clear();
      _descriptionController.clear();
      _tagsController.clear();
      _linkController.clear();
      setState(() {
        _category = TalentCategory.development;
        _accentIndex = 0;
      });
      FocusScope.of(context).unfocus();
      widget.onPublished?.call();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewTitle = _titleController.text.trim().isEmpty
        ? 'Your Showcase Title'
        : _titleController.text.trim();

    return Scaffold(
      appBar: widget.isEmbeddedTab
          ? null
          : AppBar(title: const Text('Publish Showcase')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  widget.isEmbeddedTab ? 16 : 8,
                  16,
                  widget.isEmbeddedTab ? 116 : 32,
                ),
                children: [
                  if (widget.isEmbeddedTab) ...[
                    Text(
                      'Create Showcase',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Share a project, tutorial, or creative piece with campus',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                Text(
                  'Live Preview',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                GradientBanner(
                  accentIndex: _accentIndex,
                  category: _category,
                  height: 150,
                  bottomWidget: Text(
                    previewTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Cover Theme',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(AppColors.gradients.length, (index) {
                    final colors = AppColors.gradients[index];
                    final selected = index == _accentIndex;
                    return InkWell(
                      onTap: () => setState(() => _accentIndex = index),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: colors),
                          border: selected
                              ? Border.all(
                                  color: theme.colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Campus EcoTracker App',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 4) {
                      return 'Please enter at least 4 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<TalentCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: TalentCategory.selectable.map((category) {
                    return DropdownMenuItem<TalentCategory>(
                      value: category,
                      child: Row(
                        children: [
                          Icon(category.icon, size: 18),
                          const SizedBox(width: 10),
                          Text(category.label),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _category = value;
                      _accentIndex = value.defaultAccentIndex;
                    });
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Share what you created, tools used, and what you learned...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 12) {
                      return 'Tell us a bit more (at least 12 characters).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma-separated)',
                    hintText: 'Flutter, Design, Open Source',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _linkController,
                  decoration: const InputDecoration(
                    labelText: 'Project / Demo Link (optional)',
                    hintText: 'github.com/username/project',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _publish,
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: const Text('Publish to Talenta'),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
