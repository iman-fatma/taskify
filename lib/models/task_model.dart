// task_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Task {
  final String id; // Firestore doc id
  final String title;
  final String description;
  final DateTime date;
  final Color color;
  final bool isDone;
  final String priority;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.color,
    this.isDone = false,
    this.priority = 'Medium',
  });

  String get formattedDate => DateFormat('d MMM').format(date);

  // Firestore mein likhne ke liye — Color ko int (ARGB) mein store karte hain
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date), // DateTime ko Timestamp mein convert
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
      color: Color(map['color'] ?? 0xFF8DE8C0),
      isDone: map['isDone'] ?? false,
      priority: map['priority'] ?? 'Medium',
    );
  }

  // Copy with — status toggle karte waqt kaam aayega
  Task copyWith({bool? isDone, String? priority}) {
    return Task(
      id: id,
      title: title,
      description: description,
      date: date,
      color: color,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
    );
  }
}