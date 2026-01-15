import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/account.dart';
import '../providers/account_provider.dart';
import '../theme/colors.dart';

class ManageAccountsScreen extends StatelessWidget {
  const ManageAccountsScreen({super.key});

  void _showAddEditDialog(BuildContext context, {Account? account}) {
    final _nameController = TextEditingController(text: account?.name);
    final _balanceController = TextEditingController(
      text: account?.initialBalance.toString() ?? '0',
    );
    // Default values
    String _selectedType = account?.type ?? 'Cash';
    int _selectedColor = account?.color ?? 0xFF4CAF50;
    int _selectedIcon = account?.iconCodePoint ?? 0xe3f7; // attach_money

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: Text(
          account == null ? 'Tambah Akun' : 'Edit Akun',
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Akun',
                  filled: true,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _balanceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Saldo Awal',
                  filled: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedType,
                items: ['Cash', 'Bank', 'E-Wallet', 'Other']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) => _selectedType = val!,
                decoration: const InputDecoration(
                  labelText: 'Tipe',
                  filled: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text;
              final balance = double.tryParse(_balanceController.text) ?? 0.0;

              if (name.isNotEmpty) {
                if (account == null) {
                  // Add
                  Provider.of<AccountProvider>(
                    context,
                    listen: false,
                  ).addAccount(
                    Account(
                      name: name,
                      type: _selectedType,
                      color: _selectedColor, // Simplification for now
                      iconCodePoint: _selectedIcon,
                      initialBalance: balance,
                    ),
                  );
                } else {
                  // Edit (Update Hive object directly)
                  account.name = name;
                  account.type = _selectedType;
                  account.initialBalance = balance;
                  // account.save() is called via provider update to notify listeners
                  Provider.of<AccountProvider>(
                    context,
                    listen: false,
                  ).updateAccount(account);
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Akun')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: accountProvider.accounts.length,
        itemBuilder: (ctx, i) {
          final acc = accountProvider.accounts[i];
          return Card(
            color: AppColors.surfaceDark,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(acc.color),
                child: Icon(
                  IconData(acc.iconCodePoint, fontFamily: 'MaterialIcons'),
                  color: Colors.white,
                ),
              ),
              title: Text(
                acc.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${acc.type} • Rp ${acc.initialBalance.toStringAsFixed(0)}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: AppColors.errorRed),
                onPressed: () {
                  // Confirm delete
                  showDialog(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('Hapus Akun?'),
                      content: const Text(
                        'Transaksi terkait tidak akan terhapus, namun referensi akun akan hilang.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () {
                            Provider.of<AccountProvider>(
                              context,
                              listen: false,
                            ).deleteAccount(acc);
                            Navigator.pop(dCtx);
                          },
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              onTap: () => _showAddEditDialog(context, account: acc),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
