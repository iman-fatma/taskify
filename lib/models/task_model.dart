// task_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Task {
  final String id; // Firestore doc id
  final String title;
  final String description;
  final DateTime date; // task kab banaya gaya
  final DateTime? dueDate; // task ki due date (optional)
  final Color color;
  final bool isDone;
  final String priority;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.dueDate,
    required this.color,
    this.isDone = false,
    this.priority = 'Medium',
  });

  String get formattedDate => DateFormat('d MMM').format(date);

  // Due date ka formatted text, e.g. "15 Oct 2026" (null ho to null)
  String? get formattedDueDate =>
      dueDate == null ? null : DateFormat('d MMM yyyy').format(dueDate!);

  // Firestore mein likhne ke liye — Color ko int (ARGB) mein store karte hain
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date), // DateTime ko Timestamp mein convert
      // dueDate null ho to null hi save hoga
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'color': color.value,
      'isDone': isDone,
      'priority': priority,
    };
  }

  // Firestore se padhne ke liye
  factory Task.fromMap(String id, Map<String, dynamic> map) {
    return Task(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      // purane tasks mein dueDate field nahi hoga, isliye null check zaroori hai
      dueDate: map['dueDate'] != null
          ? (map['dueDate'] as Timestamp).toDate()
          : null,
      color: Color(map['color'] ?? 0xFF8DE8C0),
      isDone: map['isDone'] ?? false,
      priority: map['priority'] ?? 'Medium',
    );
  }

  // Copy with — status toggle karte waqt kaam aayega
  // clearDueDate: true dene se dueDate hata di jati hai
  Task copyWith({
    bool? isDone,
    String? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id,
      title: title,
      description: description,
      date: date,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      color: color,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
    );
  }
}