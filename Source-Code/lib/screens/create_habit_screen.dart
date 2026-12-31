import 'package:material_ui/material_ui.dart';

class NewHabitData {
  const NewHabitData({
    required this.name,
    required this.category,
    required this.dailyGoal,
    required this.icon,
  });

  final String name;
  final String category;
  final String dailyGoal;
  final IconData icon;
}

class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({
    super.key,
    this.initialName,
    this.initialCategory,
    this.initialGoal,
  });

  final String? initialName;
  final String? initialCategory;
  final String? initialGoal;

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _goalController = TextEditingController();

  static const _categories = <String, IconData>{
    'Water': Icons.water_drop_outlined,
    'Maintenance': Icons.build_outlined,
    'Planning': Icons.cloud_outlined,
    'Energy': Icons.bolt_outlined,
    'Wellness': Icons.self_improvement_outlined,
  };

  late String _selectedCategory;

  bool get _isEditing => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _goalController.text = widget.initialGoal ?? '';
    _selectedCategory = _categories.containsKey(widget.initialCategory)
        ? widget.initialCategory!
        : 'Water';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(
      NewHabitData(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        dailyGoal: _goalController.text.trim(),
        icon: _categories[_selectedCategory] ?? Icons.check_circle_outline,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'Create Habit'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'New Daily Habit',
                          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Define a habit name, pick a category, and set your daily goal.',
                          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Habit Name',
                            hintText: 'e.g., Inspect Rain Barrel',
                            prefixIcon: Icon(Icons.flag_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a habit name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Category',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _categories.entries.map((entry) {
                            final selected = _selectedCategory == entry.key;
                            return ChoiceChip(
                              selected: selected,
                              avatar: Icon(entry.value, size: 18),
                              label: Text(entry.key),
                              onSelected: (_) => setState(() => _selectedCategory = entry.key),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _goalController,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _save(),
                          decoration: const InputDecoration(
                            labelText: 'Daily Goal',
                            hintText: 'e.g., 1 check / 15 mins / 5 L',
                            prefixIcon: Icon(Icons.track_changes_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a daily goal';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _save,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: Icon(_isEditing ? Icons.save_outlined : Icons.add_task_rounded),
                          label: Text(_isEditing ? 'Update Habit' : 'Save Habit'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
