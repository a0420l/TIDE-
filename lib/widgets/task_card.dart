import 'package:flutter/material.dart';
import '../models/task.dart';

/// Displays one task row.
/// Calls [onToggle] when the checkbox or tile is tapped.
/// If [onAutoTag] is provided, a small wand button appears so Gemini can
/// classify the task's priority (the CLASSIFY pattern).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onAutoTag,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onAutoTag;

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.high:
        return const Color(0xFFEF4444); // red-500
      case Priority.low:
        return const Color(0xFF22C55E); // green-500
      case Priority.medium:
        return const Color(0xFFF59E0B); // amber-500
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: task.isDone,
              onChanged: (_) => onToggle(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: task.isDone
                        ? textTheme.bodyLarge?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.4),
                          )
                        : textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _priorityColor(task.priority),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.priority.name,
                        style: textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onAutoTag != null)
              IconButton(
                tooltip: 'Auto-tag priority with AI',
                icon: const Icon(Icons.auto_awesome, size: 18),
                onPressed: onAutoTag,
              ),
          ],
        ),
      ),
    );
  }
}
