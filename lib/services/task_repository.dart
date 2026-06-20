import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';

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

  /// FIX: uses Task.toMap() so field names are owned in one place.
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

  Future<void> deleteTask(String id) {
    return _tasksRef().doc(id).delete();
  }
}
