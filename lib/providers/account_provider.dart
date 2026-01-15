import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/account.dart';

class AccountProvider with ChangeNotifier {
  Box<Account>? _box;

  List<Account> get accounts => _box?.values.toList() ?? [];

  Future<void> init() async {
    _box = await Hive.openBox<Account>('accounts');
    if (_box!.isEmpty) {
      // Seed default accounts
      await addAccount(
        Account(
          name: 'Tunai',
          type: 'Cash',
          color: 0xFF4CAF50, // Green
          iconCodePoint: 0xe3f7, // Icons.attach_money
          initialBalance: 0,
        ),
      );
      await addAccount(
        Account(
          name: 'Bank BCA',
          type: 'Bank',
          color: 0xFF1E88E5, // Blue
          iconCodePoint: 0xe040, // Icons.account_balance
          initialBalance: 0,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> addAccount(Account account) async {
    await _box?.add(account);
    notifyListeners();
  }

  Future<void> updateAccount(Account account) async {
    await account.save();
    notifyListeners();
  }

  Future<void> deleteAccount(Account account) async {
    await account.delete();
    notifyListeners();
  }
}
