import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'account.g.dart';

@HiveType(typeId: 2)
class Account extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type; // 'Cash', 'Bank', 'E-Wallet', etc.

  @HiveField(3)
  int color; // 0xFF...

  @HiveField(4)
  int iconCodePoint;

  @HiveField(5)
  double initialBalance;

  Account({
    String? id,
    required this.name,
    required this.type,
    required this.color,
    required this.iconCodePoint,
    this.initialBalance = 0.0,
  }) : id = id ?? const Uuid().v4();
}
