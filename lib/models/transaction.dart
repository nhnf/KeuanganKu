import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  income,
  @HiveField(1)
  expense,
  @HiveField(2)
  debt, // Hutang (You owe someone)
  @HiveField(3)
  receivable, // Piutang (Someone owes you - listed as "Simpanan" or similar contextually if needed, but strict accounting separates them. User asked for "Hutang, Uang Simpanan")
  @HiveField(4)
  saving, // Uang Simpanan (Savings)
}

@HiveType(typeId: 1)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  TransactionType type;

  @HiveField(5)
  String category;

  @HiveField(6)
  String? note;

  @HiveField(7)
  String? accountId;

  @HiveField(8)
  String? attachmentPath;

  Transaction({
    String? id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
    this.note,
    this.accountId,
    this.attachmentPath,
  }) : id = id ?? const Uuid().v4();
}
