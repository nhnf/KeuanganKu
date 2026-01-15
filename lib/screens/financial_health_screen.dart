import 'package:flutter/material.dart';
import '../widgets/custom_card.dart';

class FinancialHealthScreen extends StatelessWidget {
  const FinancialHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kesehatan Keuangan")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, "Hutang (Debts)"),
          const CustomCard(
            child: ListTile(
              title: Text("Cicilan Motor"),
              subtitle: Text("Jatuh tempo: 25 Jan"),
              trailing: Text(
                "- Rp 500.000",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, "Simpanan (Savings)"),
          const CustomCard(
            child: ListTile(
              title: Text("Dana Darurat"),
              subtitle: Text("Target: Rp 10.000.000"),
              trailing: Text(
                "Rp 2.000.000",
                style: TextStyle(color: Colors.green),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
