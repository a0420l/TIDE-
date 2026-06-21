import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../models/task.dart';

/// The Gemini bridge for Tide.
///
/// Built per the handbook, but using **Firebase AI Logic** instead of Claude +
/// a server: the API key never lives in the app, and App Check (see main.dart)
/// guards every call. Two models:
///   • [_main] — a little warmth (temp 0.6) for writing/chat, capped tokens.
///   • [_json] — deterministic (temp 0.0) + JSON output for classify/extract.
class AiService {
  AiService._();
  static final AiService instance = AiService._();

  static const String _modelName = 'gemini-2.5-flash';

  final GenerativeModel _main = FirebaseAI.googleAI().generativeModel(
    model: _modelName,
    systemInstruction: Content.system(
      'You are the assistant inside Tide, a calm task app. Be warm, concise and '
      'practical. Never invent tasks the user did not mention.',
    ),
    generationConfig: GenerationConfig(temperature: 0.6, maxOutputTokens: 800),
  );

  final GenerativeModel _json = FirebaseAI.googleAI().generativeModel(
    model: _modelName,
    generationConfig: GenerationConfig(
      temperature: 0.0,
      responseMimeType: 'application/json',
    ),
  );

  // ---- Converse -------------------------------------------------------------

  /// A multi-turn chat session (the SDK keeps history for us).
  ChatSession startChat() => _main.startChat();

  /// One-shot ask.
  Future<String> ask(String prompt) async {
    final r = await _main.generateContent([Content.text(prompt)]);
    return (r.text ?? '').trim();
  }

  // ---- Summarize ------------------------------------------------------------

  Future<String> summarizeDay(List<Task> tasks) async {
    if (tasks.isEmpty) {
      return 'Nothing on your list yet — a clean slate. Add a task to get going.';
    }
    return ask(
      'Here are my tasks:\n${_taskLines(tasks)}\n\n'
      'In 2-3 short sentences, give a friendly overview of my day: what is most '
      'pressing and how much is left. Do not list every task.',
    );
  }

  // ---- Classify -------------------------------------------------------------

  /// Returns a [Priority] for a task title. Falls back to medium on any error.
  Future<Priority> classifyPriority(String title) async {
    try {
      final r = await _json.generateContent([
        Content.text(
          'Classify the urgency of this task as "high", "medium", or "low". '
          'Return JSON only: {"priority":"high|medium|low"}.\n\nTask: "$title"',
        )
      ]);
      final map = _decode(r.text);
      return _priorityFrom(map?['priority'] as String?);
    } catch (_) {
      return Priority.medium;
    }
  }

  // ---- Extract --------------------------------------------------------------

  /// Turns a plain-English note into a structured task. Returns null if the
  /// model output can't be parsed (the caller then falls back to a plain task).
  Future<ExtractedTask?> extractTask(String text) async {
    try {
      final r = await _json.generateContent([
        Content.text(
          'Turn this note into a task. Return JSON only: '
          '{"title": string, "priority": "high|medium|low"}. '
          'Keep the title short and action-oriented.\n\nNote: "$text"',
        )
      ]);
      final map = _decode(r.text);
      if (map == null) return null;
      final title = (map['title'] as String?)?.trim();
      if (title == null || title.isEmpty) return null;
      return ExtractedTask(
        title: title,
        priority: _priorityFrom(map['priority'] as String?),
      );
    } catch (_) {
      return null;
    }
  }

  // ---- Generate -------------------------------------------------------------

  Future<String> nudge(List<Task> tasks) async {
    final open = tasks.where((t) => !t.isDone).toList();
    if (open.isEmpty) {
      return ask(
          'I have finished all my tasks. Write one short, warm congratulatory line.');
    }
    return ask(
      'My open tasks:\n${_taskLines(open)}\n\n'
      'Write one short, warm, motivating line to help me start. One sentence.',
    );
  }

  Future<String> rewrite(String text) async {
    return ask(
      'Rewrite this task title to be clearer and more action-oriented. '
      'Return only the rewritten title, nothing else.\n\n"$text"',
    );
  }

  /// The capstone: order the user's real tasks (GROUNDED) by urgency.
  Future<String> planMyDay(List<Task> tasks) async {
    final open = tasks.where((t) => !t.isDone).toList();
    if (open.isEmpty) {
      return 'You have no open tasks — enjoy the calm, or add something new.';
    }
    return ask(
      'Here are my open tasks for today:\n${_taskLines(open)}\n\n'
      'Suggest a sensible order to tackle them. For each, give a one-line reason. '
      'Use a numbered list, be concise and encouraging. '
      'Only use the tasks above — do not invent new ones.',
    );
  }

  // ---- Helpers --------------------------------------------------------------

  String _taskLines(List<Task> tasks) => tasks.map((t) {
        final status = t.isDone ? 'done' : 'open';
        return '- ${t.title} [priority: ${t.priority.name}, $status]';
      }).join('\n');

  /// Defensive JSON parse: tolerates stray text around the object.
  Map<String, dynamic>? _decode(String? raw) {
    if (raw == null) return null;
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start == -1 || end == -1 || end < start) return null;
      final decoded = jsonDecode(raw.substring(start, end + 1));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Priority _priorityFrom(String? v) {
    switch (v?.toLowerCase()) {
      case 'high':
        return Priority.high;
      case 'low':
        return Priority.low;
      default:
        return Priority.medium;
    }
  }
}

/// Result of [AiService.extractTask].
class ExtractedTask {
  const ExtractedTask({required this.title, required this.priority});
  final String title;
  final Priority priority;
}
