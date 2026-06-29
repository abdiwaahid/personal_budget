import 'dart:convert';
import 'dart:io';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_budget/core/constants/app_constants.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';

class LocalBackupDataSource {
  static Future<File> exportDatabaseToFile(Isar isar) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/backups');
    
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupFile = File('${backupDir.path}/${AppConstants.backupFileName}_$timestamp.json');

    final transactions = await isar.transactionEntities.findAll();
    final categories = await isar.categoryEntities.findAll();
    final profiles = await isar.walletProfileEntities.findAll();
    final bills = await isar.billReminderEntities.findAll();

    final backupData = {
      'version': AppConstants.isarDatabaseVersion,
      'timestamp': timestamp,
      'data': {
        'transactions': transactions.map((e) => {
          'id': e.id,
          'title': e.title,
          'amount': e.amount,
          'date': e.date.toIso8601String(),
          'type': e.type.toString(),
          'notes': e.notes,
          'receiptPath': e.receiptImagePath,
          'profileId': e.profileId,
          'categoryId': e.categoryId,
        }).toList(),
        'categories': categories.map((e) => {
          'id': e.id,
          'name': e.name,
          'colorHex': e.colorHex,
          'icon': e.icon,
          'type': e.type.toString(),
          'isSystem': e.isSystem,
          'profileId': e.profileId,
        }).toList(),
        'profiles': profiles.map((e) => {
          'id': e.id,
          'name': e.name,
          'type': e.type.toString(),
          'createdAt': e.createdAt.toIso8601String(),
          'isActive': e.isActive,
        }).toList(),
        'billReminders': bills.map((e) => {
          'id': e.id,
          'title': e.title,
          'amount': e.amount,
          'dayOfMonth': e.dayOfMonth,
          'isPaid': e.isPaid,
          'isRecurring': e.isRecurring,
          'dueDate': e.dueDate.toIso8601String(),
          'paidDate': e.paidDate?.toIso8601String(),
          'profileId': e.profileId,
        }).toList(),
      },
    };

    await backupFile.writeAsString(json.encode(backupData));
    return backupFile;
  }

  static Future<void> restoreDatabaseFromJson(
    Isar isar,
    String jsonString,
  ) async {
    final Map<String, dynamic> data = json.decode(jsonString);
    final Map<String, dynamic> dbData = data['data'];

    await isar.writeAsync(() async {
      if (dbData.containsKey('transactions')) {
        final transactions = (dbData['transactions'] as List);
        for (final t in transactions) {
          await isar.transactionEntities.put(TransactionEntity(
            id: t['id'] ?? Isar.autoIncrement,
            title: t['title'],
            amount: (t['amount'] as num).toDouble(),
            date: DateTime.parse(t['date']),
            type: TransactionType.values.firstWhere(
              (e) => e.toString() == t['type'],
              orElse: () => TransactionType.expense,
            ),
            notes: t['notes'],
            receiptImagePath: t['receiptPath'],
            profileId: t['profileId'],
            categoryId: t['categoryId'].toString(),
          ));
        }
      }

      if (dbData.containsKey('categories')) {
        final categories = (dbData['categories'] as List);
        for (final c in categories) {
          await isar.categoryEntities.put(CategoryEntity(
            id: c['id'] ?? Isar.autoIncrement,
            name: c['name'],
            colorHex: c['colorHex'],
            icon: c['icon'],
            type: TransactionType.values.firstWhere(
              (e) => e.toString() == c['type'],
              orElse: () => TransactionType.expense,
            ),
            isSystem: c['isSystem'] ?? false,
            profileId: c['profileId'],
          ));
        }
      }

      if (dbData.containsKey('profiles')) {
        final profiles = (dbData['profiles'] as List);
        for (final p in profiles) {
          await isar.walletProfileEntities.put(WalletProfileEntity(
            id: p['id'] ?? Isar.autoIncrement,
            name: p['name'],
            type: ProfileType.values.firstWhere(
              (e) => e.toString() == p['type'],
              orElse: () => ProfileType.personal,
            ),
            createdAt: DateTime.parse(p['createdAt']),
            isActive: p['isActive'] ?? false,
          ));
        }
      }

      if (dbData.containsKey('billReminders')) {
        final bills = (dbData['billReminders'] as List);
        for (final b in bills) {
          await isar.billReminderEntities.put(BillReminderEntity(
            id: b['id'] ?? Isar.autoIncrement,
            title: b['title'],
            amount: (b['amount'] as num).toDouble(),
            dayOfMonth: b['dayOfMonth'],
            isPaid: b['isPaid'] ?? false,
            isRecurring: b['isRecurring'] ?? true,
            dueDate: DateTime.parse(b['dueDate']),
            paidDate: b['paidDate'] != null ? DateTime.parse(b['paidDate']) : null,
            profileId: b['profileId'],
          ));
        }
      }
    });
  }
}
