import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'transaction.dart'; // Ensure we can use TransactionType if we want to bind category to type

part 'category.g.dart';

@HiveType(typeId: 3)
class Category extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  TransactionType type; // Income or Expense

  @HiveField(3)
  int iconCodePoint;

  @HiveField(4)
  int color;

  Category({
    String? id,
    required this.name,
    required this.type,
    required this.iconCodePoint,
    required this.color,
  }) : id = id ?? const Uuid().v4();
}
