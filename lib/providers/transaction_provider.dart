import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  Box<Transaction>? _box;

  List<Transaction> get transactions => _box?.values.toList() ?? [];

  // Filtered Getters
  List<Transaction> get incomes =>
      transactions.where((tx) => tx.type == TransactionType.income).toList();

  List<Transaction> get expenses =>
      transactions.where((tx) => tx.type == TransactionType.expense).toList();

  List<Transaction> get debts =>
      transactions.where((tx) => tx.type == TransactionType.debt).toList();

  List<Transaction> get savings =>
      transactions.where((tx) => tx.type == TransactionType.saving).toList();

  double get totalBalance {
    double total = 0;
    for (var tx in transactions) {
      if (tx.type == TransactionType.income) total += tx.amount;
      if (tx.type == TransactionType.expense) total -= tx.amount;
      // Debts and Savings might not affect "Cash on Hand" balance directly depending on logic
      // But usually:
      // Savings are just money set aside? Or money moved out?
      // For now, let's assume Savings is just a category of tagging money, but if it's "moved to savings", it might be an expense from "Wallet".
      // Let's keep it simple: Balance = Income - Expense.
      // Debts owed to others (You receive money +) -> Loan is Income? No.
      // Debt: You borrowed money. You have cash +.
      // Repaying Debt: Expense.

      // Let's simplify:
      // Income (+), Expense (-)
      // Debt Tracking is separate visual list, but if you RECEIVE a loan, it's an Income logic?
      // I will implement Debt as separate list for now, not affecting main "Wallet Balance" unless user explicitly logs it as income.
    }
    return total;
  }

  Future<void> init() async {
    _box = await Hive.openBox<Transaction>('transactions');
    notifyListeners();
  }

  Future<void> addTransaction(Transaction tx) async {
    await _box?.add(tx);
    notifyListeners();
  }

  Future<void> deleteTransaction(Transaction tx) async {
    await tx.delete();
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction tx) async {
    await tx.save();
    notifyListeners();
  }

  // --- Filtering Logic ---

  List<Transaction> getTransactionsForRange(DateTime start, DateTime end) {
    return transactions.where((tx) {
      return tx.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          tx.date.isBefore(end.add(const Duration(days: 1))); // Inclusive-ish
    }).toList();
  }

  Map<String, double> calculateTotals(List<Transaction> txs) {
    double income = 0;
    double expense = 0;
    for (var tx in txs) {
      if (tx.type == TransactionType.income) income += tx.amount;
      if (tx.type == TransactionType.expense) expense += tx.amount;
    }
    return {'income': income, 'expense': expense, 'total': income - expense};
  }
}
