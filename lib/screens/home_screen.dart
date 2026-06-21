import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/task_repository.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_sheet.dart';
import 'ai_chat_screen.dart';
import 'assistant_screen.dart';
import 'plan_my_day_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskRepository _repo = TaskRepository();
  final AuthService _auth = AuthService();
  final AiService _ai = AiService.instance;

  /// Awaited and guarded with mounted so a failed sign-out surfaces a snackbar.
  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign out failed. Try again.')),
        );
      }
    }
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddTaskSheet(
        onSave: (title, priority) =>
            _repo.addTask(title: title, priority: priority),
      ),
    );
  }

  // CLASSIFY — let Gemini set a task's priority, then save it to Firestore.
  // The live stream picks up the change automatically.
  Future<void> _autoTag(Task task) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(
      content: Text('Tagging priority with AI…'),
      duration: Duration(milliseconds: 900),
    ));
    try {
      final priority = await _ai.classifyPriority(task.title);
      await _repo.updatePriority(task.id, priority);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't tag that one — try again.")),
      );
    }
  }

  void _openAi(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Gemini features',
            onSelected: (v) {
              switch (v) {
                case 'plan':
                  _openAi(const PlanMyDayScreen());
                case 'assistant':
                  _openAi(const AssistantScreen());
                case 'chat':
                  _openAi(const AiChatScreen());
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'plan',
                child: ListTile(
                  leading: Icon(Icons.wb_sunny_outlined),
                  title: Text('Plan my day'),
                ),
              ),
              PopupMenuItem(
                value: 'assistant',
                child: ListTile(
                  leading: Icon(Icons.insights_outlined),
                  title: Text('Daily assistant'),
                ),
              ),
              PopupMenuItem(
                value: 'chat',
                child: ListTile(
                  leading: Icon(Icons.chat_bubble_outline),
                  title: Text('Chat with Gemini'),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddSheet,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Task>>(
        stream: _repo.watchTasks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load tasks.'));
          }
          final tasks = snapshot.data ?? const <Task>[];
          if (tasks.isEmpty) {
            return const Center(
              child: Text('No tasks yet. Tap + to add one.'),
            );
          }
          final remaining = tasks.where((t) => !t.isDone).length;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('$remaining remaining'),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onToggle: () =>
                          _repo.toggleTask(task.id, !task.isDone),
                      onAutoTag: () => _autoTag(task),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
