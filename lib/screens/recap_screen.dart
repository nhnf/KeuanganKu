import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../services/export_service.dart';
import '../theme/colors.dart';

enum RecapPeriod { weekly, monthly, yearly }

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key});

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  RecapPeriod _period = RecapPeriod.monthly;
  DateTime _currentDate = DateTime.now();

  void _navigateDate(int offset) {
    setState(() {
      if (_period == RecapPeriod.weekly) {
        _currentDate = _currentDate.add(Duration(days: offset * 7));
      } else if (_period == RecapPeriod.monthly) {
        _currentDate = DateTime(
          _currentDate.year,
          _currentDate.month + offset,
          _currentDate.day,
        );
      } else {
        _currentDate = DateTime(
          _currentDate.year + offset,
          _currentDate.month,
          _currentDate.day,
        );
      }
    });
  }

  String _getDateRangeLabel(DateTime start, DateTime end) {
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
    if (_period == RecapPeriod.yearly) {
      return DateFormat('yyyy').format(start);
    } else if (_period == RecapPeriod.monthly) {
      return DateFormat('MMMM yyyy', 'id_ID').format(start);
    }
    return '${dateFormat.format(start)} - ${dateFormat.format(end)}';
  }

  (DateTime, DateTime) _getRange() {
    DateTime start, end;
    if (_period == RecapPeriod.weekly) {
      // Find Monday
      start = _currentDate.subtract(Duration(days: _currentDate.weekday - 1));
      start = DateTime(start.year, start.month, start.day); // Trim time
      end = start.add(const Duration(days: 6, hours: 23, minutes: 59));
    } else if (_period == RecapPeriod.monthly) {
      start = DateTime(_currentDate.year, _currentDate.month, 1);
      end = DateTime(_currentDate.year, _currentDate.month + 1, 0, 23, 59);
    } else {
      start = DateTime(_currentDate.year, 1, 1);
      end = DateTime(_currentDate.year, 12, 31, 23, 59);
    }
    return (start, end);
  }

  @override
  Widget build(BuildContext context) {
    final (start, end) = _getRange();
    final provider = Provider.of<TransactionProvider>(context);
    final transactions = provider.getTransactionsForRange(start, end);
    final totals = provider.calculateTotals(transactions);
    final currency = NumberFormat.compactCurrency(
      locale: 'id_ID',
      symbol: 'Rp',
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Laporan & Rekapan")),
      body: Column(
        children: [
          // 1. Period Selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SegmentedButton<RecapPeriod>(
              segments: const [
                ButtonSegment(value: RecapPeriod.weekly, label: Text("Min")),
                ButtonSegment(value: RecapPeriod.monthly, label: Text("Bul")),
                ButtonSegment(value: RecapPeriod.yearly, label: Text("Tah")),
              ],
              selected: {_period},
              onSelectionChanged: (Set<RecapPeriod> newSelection) {
                setState(() => _period = newSelection.first);
              },
            ),
          ),

          // 2. Date Navigator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => _navigateDate(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                _getDateRangeLabel(start, end),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => _navigateDate(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Totals
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryBox(
                    label: "Masuk",
                    value: currency.format(totals['income']),
                    color: AppColors.successGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryBox(
                    label: "Keluar",
                    value: currency.format(totals['expense']),
                    color: AppColors.errorRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SummaryBox(
              label: "Total Sisa (Net)",
              value: currency.format(totals['total']),
              color: (totals['total'] ?? 0) >= 0
                  ? AppColors.tealAccent
                  : AppColors.errorRed,
              isLarge: true,
            ),
          ),

          const SizedBox(height: 32),

          // 4. Action Buttons
          const Text("Ekspor Laporan"),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () =>
                    ExportService.exportPdf(transactions, start, end),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("PDF"),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    ExportService.exportExcel(transactions, start, end),
                icon: const Icon(Icons.table_chart),
                label: const Text("Excel"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isLarge;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isLarge ? 24 : 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
