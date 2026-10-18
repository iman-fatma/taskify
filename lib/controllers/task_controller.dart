import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:taskify/models/task_model.dart';

class TaskController extends GetxController {
  final _db = FirebaseFirestore.instance;
  final RxList<Task> tasks = <Task>[].obs;
  final RxBool isLoading = true.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _taskSubscription;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _db.collection('users').doc(_uid).collection('tasks');

  @override
  void onInit() {
    super.onInit();
    _listenToTasks();
  }

  void _listenToTasks() {
    _taskSubscription = _tasksRef.snapshots().listen((snapshot) {
      tasks.value = snapshot.docs
          .map((doc) => Task.fromMap(doc.id, doc.data()))
          .toList();
      isLoading.value = false;
    });
  }

  @override
  void onClose() {
    _taskSubscription?.cancel();
    super.onClose();
  }

  Future<void> addTask({
    required String title,
    required String description,
    required int colorValue,
    required String priority,
    DateTime? dueDate, // optional — user ne date select ki ho to aayegi
  }) async {
    final newTask = Task(
      title: title,
      description: description,
      date: DateTime.now(),
      dueDate: dueDate,
      color: Color(colorValue),
      priority: priority,
      id: '',
    );
    await _tasksRef.add(newTask.toMap());
  }

  Future<void> toggleDone(Task task) async {
    await _tasksRef.doc(task.id).update({'isDone': !task.isDone});
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksRef.doc(taskId).delete();
  }

  Future<void> updateTask(Task task) async {
    await _tasksRef.doc(task.id).update(task.toMap());
  }

  Future<void> editTask({
    required String taskId,
    required String title,
    required String description,
    required int colorValue,
    required String priority,
    DateTime? dueDate, // null = due date hata do (ya set hi nahi thi)
  }) async {
    await _tasksRef.doc(taskId).update({
      'title': title,
      'description': description,
      'color': colorValue,
      'priority': priority,
      // null likhne se Firestore mein field null ho jati hai (clear)
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
    });
  }
}