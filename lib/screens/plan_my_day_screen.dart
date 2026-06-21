import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/task_repository.dart';
import '../theme/tide_colors.dart';

/// "Plan my day" — the capstone.
///
/// Reads your REAL Firestore tasks -> hands the titles to Gemini -> shows the
/// suggested order. The AI only *suggests*; it never edits your data.
class PlanMyDayScreen extends StatefulWidget {
  const PlanMyDayScreen({super.key});

  @override
  State<PlanMyDayScreen> createState() => _PlanMyDayScreenState();
}

class _PlanMyDayScreenState extends State<PlanMyDayScreen> {
  final _ai = AiService.instance;
  final _repo = TaskRepository();
  String? _plan;
  bool _loading = false;

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _plan = null;
    });
    try {
      final tasks = await _repo.snapshotTasks(); // GROUNDING: real tasks
      final plan = await _ai.planMyDay(tasks);
      if (mounted) setState(() => _plan = plan);
    } catch (_) {
      if (mounted) {
        setState(() => _plan = 'Something went wrong — tap to try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan my day'),
        backgroundColor: TideColors.accent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _plan == null
                      ? const Center(
                          child: Text(
                            'Tap below and Gemini will order your tasks\n'
                            'by urgency — grounded in your real list.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.black45, height: 1.5),
                          ),
                        )
                      : Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: TideColors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: SingleChildScrollView(
                              child: Text(
                                _plan!,
                                style: const TextStyle(
                                    height: 1.5, fontSize: 16),
                              ),
                            ),
                          ),
                        ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _generate,
              style: FilledButton.styleFrom(
                backgroundColor: TideColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Plan my day'),
            ),
          ],
        ),
      ),
    );
  }
}
