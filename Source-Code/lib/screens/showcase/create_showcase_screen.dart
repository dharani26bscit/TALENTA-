import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/talent_category.dart';
import '../../state/talenta_controller.dart';
import '../../widgets/gradient_banner.dart';

enum _CreateMode { offer, request }

class CreateShowcaseScreen extends StatefulWidget {
  const CreateShowcaseScreen({
    super.key,
    this.isEmbeddedTab = false,
    this.onPublished,
    this.onRequestSent,
  });

  final bool isEmbeddedTab;
  final VoidCallback? onPublished;
  final VoidCallback? onRequestSent;

  @override
  State<CreateShowcaseScreen> createState() => _CreateShowcaseScreenState();
}

class _CreateShowcaseScreenState extends State<CreateShowcaseScreen> {
  static const List<(String, IconData)> _methods = [
    ('1-on-1 Skill Swap', Icons.swap_horiz_rounded),
    ('Online Video Call', Icons.video_call_rounded),
    ('In-Person Meetup', Icons.location_on_outlined),
    ('Self-Paced Guide', Icons.menu_book_rounded),
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  final _linkController = TextEditingController();

  final _reqFormKey = GlobalKey<FormState>();
  final _reqTopicController = TextEditingController();
  final _reqMessageController = TextEditingController();

  _CreateMode _mode = _CreateMode.offer;
  TalentCategory _category = TalentCategory.technology;
  int _accentIndex = 0;

  String? _selectedMentorId;
  TalentCategory _reqCategory = TalentCategory.technology;
  String _reqMethod = _methods.first.$1;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    _linkController.dispose();
    _reqTopicController.dispose();
    _reqMessageController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    _tagsController.clear();
    _linkController.clear();
    setState(() {
      _category = TalentCategory.technology;
      _accentIndex = 0;
    });
    FocusScope.of(context).unfocus();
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
      const SnackBar(content: Text('Your skill is now live on Talenta!')),
    );

    if (widget.isEmbeddedTab) {
      _clearForm();
      widget.onPublished?.call();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _clearRequestForm() {
    _reqFormKey.currentState?.reset();
    _reqTopicController.clear();
    _reqMessageController.clear();
    setState(() {
      _reqCategory = TalentCategory.technology;
      _reqMethod = _methods.first.$1;
    });
    FocusScope.of(context).unfocus();
  }

  void _sendRequest() {
    if (!(_reqFormKey.currentState?.validate() ?? false)) return;
    final controller = TalentaScope.of(context);
    final mentorId = _selectedMentorId ?? controller.students.first.id;
    final mentor = controller.studentById(mentorId);

    controller.sendSkillRequest(
      studentId: mentorId,
      skillTopic: '${_reqTopicController.text.trim()} ($_reqMethod)',
      message: _reqMessageController.text.trim(),
      category: _reqCategory,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Request sent to ${mentor.name} ($_reqMethod)! Check Requests.',
        ),
      ),
    );

    _clearRequestForm();
    if (widget.isEmbeddedTab) {
      widget.onRequestSent?.call();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = TalentaScope.of(context);
    _selectedMentorId ??= controller.students.first.id;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final previewTitle = _titleController.text.trim().isEmpty
        ? 'Your Skill Title'
        : _titleController.text.trim();

    return Scaffold(
      appBar: widget.isEmbeddedTab
          ? null
          : AppBar(
              title: Text(
                _mode == _CreateMode.offer
                    ? 'Offer a Skill'
                    : 'Request a Skill',
              ),
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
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
                    _mode == _CreateMode.offer
                        ? 'Offer a Skill'
                        : 'Request a Skill',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _mode == _CreateMode.offer
                        ? 'Share what you can teach and connect with community learners'
                        : 'Let community mentors know what skill you want to learn next',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                SegmentedButton<_CreateMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: _CreateMode.offer,
                      icon: Icon(Icons.auto_awesome_rounded, size: 17),
                      label: Text('Offer a Skill'),
                    ),
                    ButtonSegment(
                      value: _CreateMode.request,
                      icon: Icon(Icons.school_rounded, size: 17),
                      label: Text('Request a Skill'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() => _mode = selection.first);
                  },
                ),
                const SizedBox(height: 18),
                if (_mode == _CreateMode.request)
                  Form(
                    key: _reqFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'What do you want to learn?',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedMentorId,
                                  decoration: const InputDecoration(
                                    labelText: 'Ask Mentor',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  items: controller.students.map((student) {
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
                                      setState(() => _selectedMentorId = value);
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<TalentCategory>(
                                  initialValue: _reqCategory,
                                  decoration: const InputDecoration(
                                    labelText: 'Category',
                                    prefixIcon: Icon(Icons.category_outlined),
                                  ),
                                  items: TalentCategory.selectable.map((cat) {
                                    return DropdownMenuItem<TalentCategory>(
                                      value: cat,
                                      child: Row(
                                        children: [
                                          Icon(cat.icon, size: 18),
                                          const SizedBox(width: 10),
                                          Text(cat.label),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _reqCategory = value);
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _reqTopicController,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Skill Name',
                                    hintText:
                                        'e.g. Spanish Basics or React Hooks',
                                    prefixIcon: Icon(Icons.school_outlined),
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().length < 3) {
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
                                    final selected = _reqMethod == label;
                                    return ChoiceChip(
                                      selected: selected,
                                      showCheckmark: false,
                                      avatar: Icon(
                                        icon,
                                        size: 15,
                                        color: selected
                                            ? Colors.white
                                            : scheme.primary,
                                      ),
                                      label: Text(label),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : scheme.onSurface,
                                      ),
                                      selectedColor: scheme.primary,
                                      backgroundColor:
                                          scheme.surfaceContainerLowest,
                                      side: BorderSide(
                                        color: selected
                                            ? scheme.primary
                                            : scheme.outlineVariant.withValues(
                                                alpha: 0.8,
                                              ),
                                      ),
                                      onSelected: (_) =>
                                          setState(() => _reqMethod = label),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _reqMessageController,
                                  maxLines: 4,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Message',
                                    hintText:
                                        'Explain your goal, current level, or what skill you can swap in return...',
                                    alignLabelWithHint: true,
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().length < 8) {
                                      return 'Please write a short message (at least 8 characters).';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: _clearRequestForm,
                              child: const Text('Clear'),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppColors.brandGradient,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: scheme.primary.withValues(
                                        alpha: 0.30,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: _sendRequest,
                                    child: const SizedBox(
                                      height: 50,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.send_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Send Skill Request',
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
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Skill Details',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _titleController,
                          onChanged: (_) => setState(() {}),
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText:
                                'e.g. Flutter UI Basics or Acoustic Guitar',
                            prefixIcon: Icon(Icons.auto_awesome_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 4) {
                              return 'Please enter a skill title (at least 4 characters).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<TalentCategory>(
                          initialValue: _category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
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
                            hintText:
                                'Describe what you will teach, experience level, and what learners will gain...',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 12) {
                              return 'Tell learners a bit more (at least 12 characters).';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _tagsController,
                          decoration: const InputDecoration(
                            labelText: 'Tags (comma-separated, optional)',
                            hintText: 'Beginner Friendly, Hands-On, Live',
                            prefixIcon: Icon(Icons.tag_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _linkController,
                          decoration: const InputDecoration(
                            labelText: 'Resource / Demo Link (optional)',
                            hintText: 'github.com/username/project',
                            prefixIcon: Icon(Icons.link_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _clearForm,
                      child: const Text('Clear'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DecoratedBox(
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
                            onTap: _publish,
                            child: const SizedBox(
                              height: 50,
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.rocket_launch_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Publish Skill',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
