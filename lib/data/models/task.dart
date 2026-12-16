
import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening }

enum Category { health, work, personal }

/// Immutable. To change a task, create a copy: task.copyWith(done: true).
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.time,
    required this.date,
    this.description = '',
    this.category,
    this.done = false,
  });

  final String id;
  final String title;
  final String description;
  final TimeOfDay time;
  final DateTime date; // date only (no time part)
  final Category? category;
  final bool done;

  DayPart get part => time.hour < 12
      ? DayPart.morning
      : (time.hour < 17 ? DayPart.afternoon : DayPart.evening);

  int get minutes => time.hour * 60 + time.minute;

  Task copyWith({bool? done}) => Task(
        id: id,
        title: title,
        description: description,
        time: time,
        date: date,
        category: category,
        done: done ?? this.done,
      );
}
