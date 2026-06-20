import 'package:flutter/material.dart';
import '../models/task.dart';

/// Bottom sheet for creating a new task.
/// Calls [onSave] with the title and priority, then pops itself.
/// The caller (HomeScreen) passes the onSave that writes to Firestore.
class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, required this.onSave});

  final void Function(String title, Priority priority) onSave;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final TextEditingController _titleController = TextEditingController();
  Priority _priority = Priority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    widget.onSave(title, _priority);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // viewInsets.bottom keeps the sheet above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'New task',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Task title',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          SegmentedButton<Priority>(
            segments: const [
              ButtonSegment(
                value: Priority.low,
                label: Text('Low'),
                icon: Icon(Icons.arrow_downward, size: 14),
              ),
              ButtonSegment(
                value: Priority.medium,
                label: Text('Medium'),
                icon: Icon(Icons.remove, size: 14),
              ),
              ButtonSegment(
                value: Priority.high,
                label: Text('High'),
                icon: Icon(Icons.arrow_upward, size: 14),
              ),
            ],
            selected: {_priority},
            onSelectionChanged: (s) => setState(() => _priority = s.first),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            child: const Text('Save Task'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
