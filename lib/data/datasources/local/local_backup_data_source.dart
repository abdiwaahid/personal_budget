import 'dart:convert';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_budget/core/constants/app_constants.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';

class LocalBackupDataSource {
  static Future<File> exportDatabaseToFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/backups');

    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupFile = File('${backupDir.path}/${AppConstants.backupFileName}_$timestamp.json');

    final transactions = Hive.box(DbBoxNames.transactions).values.toList();
    final categories = Hive.box(DbBoxNames.categories).values.toList();
    final profiles = Hive.box(DbBoxNames.profiles).values.toList();
    final bills = Hive.box(DbBoxNames.bills).values.toList();

    final backupData = {
      'version': AppConstants.isarDatabaseVersion,
      'timestamp': timestamp,
      'data': {
        'transactions': transactions.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        'categories': categories.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        'profiles': profiles.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        'billReminders': bills.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
      },
    };

    await backupFile.writeAsString(json.encode(backupData));
    return backupFile;
  }

  static Future<void> restoreDatabaseFromJson(String jsonString) async {
    final Map<String, dynamic> data = json.decode(jsonString);
    final Map<String, dynamic> dbData = data['data'];

    final transactionsBox = Hive.box(DbBoxNames.transactions);
    final categoriesBox = Hive.box(DbBoxNames.categories);
    final profilesBox = Hive.box(DbBoxNames.profiles);
    final billsBox = Hive.box(DbBoxNames.bills);

    if (dbData.containsKey('transactions')) {
      for (final t in dbData['transactions'] as List) {
        final map = Map<String, dynamic>.from(t as Map);
        await transactionsBox.put(map['id'] as String, map);
      }
    }

    if (dbData.containsKey('categories')) {
      for (final c in dbData['categories'] as List) {
        final map = Map<String, dynamic>.from(c as Map);
        await categoriesBox.put(map['id'] as String, map);
      }
    }

    if (dbData.containsKey('profiles')) {
      for (final p in dbData['profiles'] as List) {
        final map = Map<String, dynamic>.from(p as Map);
        await profilesBox.put(map['id'] as String, map);
      }
    }

    if (dbData.containsKey('billReminders')) {
      for (final b in dbData['billReminders'] as List) {
        final map = Map<String, dynamic>.from(b as Map);
        await billsBox.put(map['id'] as String, map);
      }
    }
  }
}
