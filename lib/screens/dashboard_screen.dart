import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/custom_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          // Calculate totals
          double income = provider.incomes.fold(
            0,
            (sum, tx) => sum + tx.amount,
          );
          double expense = provider.expenses.fold(
            0,
            (sum, tx) => sum + tx.amount,
          );

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 80,
                floating: true,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                title: Text(
                  "Review Keuangan",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                centerTitle: false,
              ),
              SliverToBoxAdapter(
                child: BalanceCard(
                  balance: provider.totalBalance,
                  income: income,
                  expense: expense,
                ).animate().fade().scale(),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    "Transaksi Terakhir",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              if (provider.transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        "Belum ada transaksi",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      // Show only last 5
                      final tx = provider.transactions.reversed.toList()[index];
                      return CustomCard(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: tx.type.name == 'income'
                                ? Colors.green.withOpacity(0.2)
                                : Colors.red.withOpacity(0.2),
                            child: Icon(
                              tx.type.name == 'income'
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: tx.type.name == 'income'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          title: Text(
                            tx.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(tx.date.toString().split(' ')[0]),
                          trailing: Text(
                            "Rp ${tx.amount.toStringAsFixed(0)}",
                            style: TextStyle(
                              color: tx.type.name == 'income'
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ).animate().slideX(delay: (50 * index).ms);
                    },
                    childCount: provider.transactions.length > 5
                        ? 5
                        : provider.transactions.length,
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ), // Bottom padding
            ],
          );
        },
      ),
    );
  }
}
