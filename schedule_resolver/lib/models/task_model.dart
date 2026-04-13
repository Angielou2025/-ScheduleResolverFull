import 'package:flutter/material.dart';

class TaskModel {
  final String id;
  final String title;
  final String category;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int urgency;
  final int importance;
  final double estimatedEffortHours;
  final String energyLevel;

  TaskModel({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.urgency,
    required this.importance,
    required this.estimatedEffortHours,
    required this.energyLevel,
  });

  Map<String, dynamic> toJson() {
    // Mas maganda ang format na HH:mm (halimbawa 10:05 sa halip na 10:5)
    String formatTime(TimeOfDay time) {
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }

    return {
      'id': id,
      'title': title,
      'category': category,
      'date': date.toIso8601String().split('T').first,
      'startTime': formatTime(startTime),
      'endTime': formatTime(endTime),
      'urgency': urgency,
      'importance': importance,
      'estimatedEffortHours': estimatedEffortHours,
      'energyLevel': energyLevel,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    TimeOfDay parseTime(String timeStr) {
      final parts = timeStr.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }

    return TaskModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? '',
      date: DateTime.parse(json['date']),
      startTime: parseTime(json['startTime']),
      endTime: parseTime(json['endTime']),
      urgency: json['urgency'] ?? 0,
      importance: json['importance'] ?? 0,
      estimatedEffortHours: (json['estimatedEffortHours'] as num).toDouble(),
      energyLevel: json['energyLevel'] ?? 'Medium',
    );
  }
}