import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../providers/account_provider.dart';
import '../widgets/custom_card.dart';
import 'edit_transaction_sheet.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _deleteTransaction(BuildContext context, Transaction tx) async {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    // Reverse the transaction effect on account balance
    if (tx.accountId != null) {
      try {
        final account = accountProvider.accounts.firstWhere(
          (a) => a.id == tx.accountId,
        );
        if (tx.type == TransactionType.income) {
          account.initialBalance -= tx.amount;
        } else if (tx.type == TransactionType.expense) {
          account.initialBalance += tx.amount;
        }
        await accountProvider.updateAccount(account);
      } catch (e) {
        // Account might have been deleted
      }
    }

    // Delete the transaction
    await transactionProvider.deleteTransaction(tx);
  }

  void _showDeleteConfirmation(BuildContext context, Transaction tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Transaksi"),
        content: Text(
          "Apakah Anda yakin ingin menghapus transaksi \"${tx.title}\"?\n\nSaldo akun akan dikembalikan secara otomatis.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteTransaction(context, tx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Transaksi \"${tx.title}\" telah dihapus"),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, Transaction tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditTransactionSheet(transaction: tx),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Riwayat Transaksi")),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.transactions.isEmpty) {
            return const Center(child: Text("Belum ada data"));
          }
          final sorted = provider.transactions.reversed.toList();
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final tx = sorted[index];
              return Dismissible(
                key: Key(tx.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  _showDeleteConfirmation(context, tx);
                  return false; // We handle deletion in the dialog
                },
                child: CustomCard(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    onTap: () => _showEditSheet(context, tx),
                    leading: CircleAvatar(
                      backgroundColor: tx.type == TransactionType.income
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      child: Icon(
                        tx.type == TransactionType.income
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: tx.type == TransactionType.income
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    title: Text(tx.title),
                    subtitle: Text(
                      "${tx.category} • ${tx.date.toString().split(' ')[0]}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Rp ${tx.amount.toStringAsFixed(0)}",
                          style: TextStyle(
                            color: tx.type == TransactionType.income
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_right, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
