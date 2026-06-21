import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/task_repository.dart';
import '../theme/tide_colors.dart';

/// Daily assistant — two grounded one-shot features:
///   • SUMMARIZE — a one-glance overview of your open tasks.
///   • GENERATE  — a short, warm nudge to get started.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ai = AiService.instance;
  final _repo = TaskRepository();
  String? _summary;
  String? _nudge;
  bool _loadingSummary = false;
  bool _loadingNudge = false;

  Future<void> _summarize() async {
    setState(() => _loadingSummary = true);
    try {
      final tasks = await _repo.snapshotTasks();
      final text = await _ai.summarizeDay(tasks);
      if (mounted) setState(() => _summary = text);
    } catch (_) {
      if (mounted) setState(() => _summary = 'Could not summarize — try again.');
    } finally {
      if (mounted) setState(() => _loadingSummary = false);
    }
  }

  Future<void> _makeNudge() async {
    setState(() => _loadingNudge = true);
    try {
      final tasks = await _repo.snapshotTasks();
      final text = await _ai.nudge(tasks);
      if (mounted) setState(() => _nudge = text);
    } catch (_) {
      if (mounted) setState(() => _nudge = 'Could not generate — try again.');
    } finally {
      if (mounted) setState(() => _loadingNudge = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily assistant'),
        backgroundColor: TideColors.accent,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _ActionCard(
            title: 'Summarize my day',
            description:
                'A one-glance overview of your open tasks. (Summarize)',
            buttonLabel: 'Summarize',
            loading: _loadingSummary,
            result: _summary,
            onPressed: _summarize,
          ),
          const SizedBox(height: 16),
          _ActionCard(
            title: 'Encouraging nudge',
            description: 'A short, warm line to help you start. (Generate)',
            buttonLabel: 'Motivate me',
            loading: _loadingNudge,
            result: _nudge,
            onPressed: _makeNudge,
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.loading,
    required this.result,
    required this.onPressed,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final bool loading;
  final String? result;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: TideColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: TideColors.accent),
            ),
            const SizedBox(height: 4),
            Text(description,
                style: const TextStyle(color: Colors.black54, height: 1.4)),
            const SizedBox(height: 14),
            if (loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (result != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: TideColors.accent.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(result!,
                    style: const TextStyle(height: 1.5, fontSize: 15)),
              ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: loading ? null : onPressed,
                style:
                    FilledButton.styleFrom(backgroundColor: TideColors.accent),
                icon: const Icon(Icons.play_arrow),
                label: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
