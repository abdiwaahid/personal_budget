import 'package:isar/isar.dart';
import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';

part 'database_schema.g.dart';

@collection
class TransactionEntity {
  Id id = Isar.autoIncrement;

  late String title;
  late double amount;
  late DateTime date;
  late TransactionType type;
  late String? notes;
  late String? receiptImagePath;

  @Index()
  late String profileId;

  @Index()
  late String categoryId;
}

@collection
class CategoryEntity {
  Id id = Isar.autoIncrement;

  late String name;
  late String colorHex;
  late String icon;
  late TransactionType type;
  late bool isSystem;

  @Index()
  late String profileId;
}

@collection
class WalletProfileEntity {
  Id id = Isar.autoIncrement;

  late String id;
  late String name;
  late ProfileType type;
  late DateTime createdAt;
  late bool isActive;
}

@collection
class BillReminderEntity {
  Id id = Isar.autoIncrement;

  late String title;
  late double amount;
  late int dayOfMonth;
  late bool isPaid;
  late bool isRecurring;
  late DateTime dueDate;
  late DateTime? paidDate;

  @Index()
  late String profileId;
}

part 'database_schema.g.dart';
