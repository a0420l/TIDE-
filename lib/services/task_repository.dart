import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';

/// Your Firestore task repository — unchanged CRUD, plus two small additions
/// used by the Gemini features:
///   • snapshotTasks()  — one-time read used to GROUND "Plan my day" / summaries
///   • updatePriority() — lets the CLASSIFY (auto-tag) feature save its result
class TaskRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Always points at the signed-in user's task subcollection.
  CollectionReference<Map<String, dynamic>> _tasksRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('tasks');
  }

  /// Live, real-time stream of this user's tasks (newest first).
  Stream<List<Task>> watchTasks() {
    return _tasksRef()
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Task.fromDoc).toList());
  }

  /// One-time read of the current tasks. The AI features call this so the model
  /// is GROUNDED in the user's real list instead of guessing.
  Future<List<Task>> snapshotTasks() async {
    final snap =
        await _tasksRef().orderBy('createdAt', descending: true).get();
    return snap.docs.map(Task.fromDoc).toList();
  }

  /// Uses Task.toMap() so field names are owned in one place.
  /// createdAt is null here → toMap() writes FieldValue.serverTimestamp().
  Future<void> addTask({
    required String title,
    required Priority priority,
  }) {
    final task = Task(id: '', title: title, priority: priority);
    return _tasksRef().add(task.toMap());
  }

  Future<void> toggleTask(String id, bool isDone) {
    return _tasksRef().doc(id).update({'done': isDone});
  }

  /// Used by the AI auto-tag (CLASSIFY) feature to save the suggested priority.
  Future<void> updatePriority(String id, Priority priority) {
    return _tasksRef().doc(id).update({'priority': priority.name});
  }

  Future<void> deleteTask(String id) {
    return _tasksRef().doc(id).delete();
  }
}
