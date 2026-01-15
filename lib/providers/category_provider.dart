import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/category.dart';
import '../models/transaction.dart'; // for TransactionType

class CategoryProvider with ChangeNotifier {
  Box<Category>? _box;

  List<Category> get categories => _box?.values.toList() ?? [];

  List<Category> get expenseCategories =>
      categories.where((c) => c.type == TransactionType.expense).toList();

  List<Category> get incomeCategories =>
      categories.where((c) => c.type == TransactionType.income).toList();

  Future<void> init() async {
    _box = await Hive.openBox<Category>('categories');
    if (_box!.isEmpty) {
      // Seed Default Categories
      // Expenses
      await addCategory(
        Category(
          name: 'Makanan',
          type: TransactionType.expense,
          iconCodePoint: 0xe532,
          color: 0xFFE57373,
        ),
      ); // fastfood
      await addCategory(
        Category(
          name: 'Transportasi',
          type: TransactionType.expense,
          iconCodePoint: 0xe1d5,
          color: 0xFFFFF176,
        ),
      ); // directions_bus
      await addCategory(
        Category(
          name: 'Belanja',
          type: TransactionType.expense,
          iconCodePoint: 0xe59c,
          color: 0xFFBA68C8,
        ),
      ); // shopping_cart
      await addCategory(
        Category(
          name: 'Hiburan',
          type: TransactionType.expense,
          iconCodePoint: 0xe405,
          color: 0xFF64B5F6,
        ),
      ); // movie
      await addCategory(
        Category(
          name: 'Kesehatan',
          type: TransactionType.expense,
          iconCodePoint: 0xf1bb,
          color: 0xFF81C784,
        ),
      ); // local_hospital

      // Income
      await addCategory(
        Category(
          name: 'Gaji',
          type: TransactionType.income,
          iconCodePoint: 0xe6f2,
          color: 0xFF4CAF50,
        ),
      ); // work
      await addCategory(
        Category(
          name: 'Bonus',
          type: TransactionType.income,
          iconCodePoint: 0xe260,
          color: 0xFFFFC107,
        ),
      ); // star
    }
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    await _box?.add(category);
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    await category.save();
    notifyListeners();
  }

  Future<void> deleteCategory(Category category) async {
    await category.delete();
    notifyListeners();
  }
}
