import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_budget/core/constants/app_constants.dart';
import 'package:personal_budget/data/mappers/mappers.dart';
import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/repositories/transaction_repository.dart';
import 'package:uuid/uuid.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final Isar isar;
  TransactionRepositoryImpl(this.isar);

  @override
  Future<List<Transaction>> getTransactions({String? profileId}) async {
    final entities = await isar.transactionEntities
        .filter()
        .profileIdEqualTo(profileId ?? '')
        .sortByDateDesc()
        .findAll();

    return entities.map(TransactionMapper.fromEntity).toList();
  }

  @override
  Future<Transaction> addTransaction(Transaction transaction) async {
    final entity = TransactionMapper.toEntity(transaction);
    entity.id = Isar.autoIncrement;
    final id = await isar.writeAsync(() => isar.transactionEntities.add(entity));
    return transaction.copyWith(id: id.toString());
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    final entity = TransactionMapper.toEntity(transaction);
    entity.id = int.tryParse(transaction.id) ?? 0;
    await isar.writeAsync(() => isar.transactionEntities.put(entity));
    return transaction;
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    final id = int.tryParse(transactionId);
    if (id != null) {
      await isar.writeAsync(() => isar.transactionEntities.delete(id));
    }
  }
}

class CategoryRepositoryImpl implements CategoryRepository {
  final Isar isar;
  CategoryRepositoryImpl(this.isar);

  @override
  Future<List<Category>> getCategories({String? profileId}) async {
    final entities = await isar.categoryEntities
        .filter()
        .profileIdEqualTo(profileId ?? '')
        .findAll();

    return entities.map(CategoryMapper.fromEntity).toList();
  }

  @override
  Future<Category> addCategory(Category category) async {
    final entity = CategoryMapper.toEntity(category);
    entity.id = Isar.autoIncrement;
    final id = await isar.writeAsync(() => isar.categoryEntities.add(entity));
    return category.copyWith(id: id.toString());
  }

  @override
  Future<Category> updateCategory(Category category) async {
    final entity = CategoryMapper.toEntity(category);
    entity.id = int.tryParse(category.id) ?? 0;
    await isar.writeAsync(() => isar.categoryEntities.put(entity));
    return category;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final id = int.tryParse(categoryId);
    if (id != null) {
      await isar.writeAsync(() => isar.categoryEntities.delete(id));
    }
  }
}

class ProfileRepositoryImpl implements ProfileRepository {
  final Isar isar;
  ProfileRepositoryImpl(this.isar);

  @override
  Future<List<WalletProfile>> getProfiles() async {
    final entities = await isar.walletProfileEntities.findAll();
    return entities.map(WalletProfileMapper.fromEntity).toList();
  }

  @override
  Future<WalletProfile> createProfile(WalletProfile profile) async {
    final entity = WalletProfileMapper.toEntity(profile);
    final id = await isar.writeAsync(() => isar.walletProfileEntities.add(entity));
    return profile.copyWith(id: id.toString());
  }

  @override
  Future<WalletProfile> setActiveProfile(String profileId) async {
    await isar.writeAsync(() async {
      final allProfiles = await isar.walletProfileEntities.findAll();
      for (var p in allProfiles) {
        p.isActive = p.id.toString() == profileId;
        await isar.walletProfileEntities.put(p);
      }
    });

    final active = await isar.walletProfileEntities
        .filter()
        .isActiveEqualTo(true)
        .findFirst();

    if (active != null) {
      return WalletProfileMapper.fromEntity(active);
    }

    final fallback = await isar.walletProfileEntities.findFirst();
    if (fallback != null) {
      return WalletProfileMapper.fromEntity(fallback);
    }

    throw Exception('No profile found');
  }

  @override
  Future<WalletProfile?> getActiveProfile() async {
    final active = await isar.walletProfileEntities
        .filter()
        .isActiveEqualTo(true)
        .findFirst();
    
    return active != null ? WalletProfileMapper.fromEntity(active) : null;
  }
}

class BillReminderRepositoryImpl implements BillReminderRepository {
  final Isar isar;
  BillReminderRepositoryImpl(this.isar);

  @override
  Future<List<BillReminder>> getBillReminders({String? profileId}) async {
    final entities = await isar.billReminderEntities
        .filter()
        .profileIdEqualTo(profileId ?? '')
        .sortByDayOfMonth()
        .findAll();

    return entities.map(BillReminderMapper.fromEntity).toList();
  }

  @override
  Future<BillReminder> addBillReminder(BillReminder reminder) async {
    final entity = BillReminderMapper.toEntity(reminder);
    entity.id = Isar.autoIncrement;
    final id = await isar.writeAsync(() => isar.billReminderEntities.add(entity));
    return reminder.copyWith(id: id.toString());
  }

  @override
  Future<BillReminder> markBillPaid(String billId, bool isPaid) async {
    final id = int.tryParse(billId);
    if (id != null) {
      await isar.writeAsync(() async {
        final entity = await isar.billReminderEntities.get(id);
        if (entity != null) {
          entity.isPaid = isPaid;
          entity.paidDate = isPaid ? DateTime.now() : null;
          await isar.billReminderEntities.put(entity);
        }
      });
    }

    final updated = await isar.billReminderEntities.get(id ?? 0);
    if (updated != null) {
      return BillReminderMapper.fromEntity(updated);
    }
    throw Exception('Bill not found');
  }

  @override
  Future<void> deleteBillReminder(String billId) async {
    final id = int.tryParse(billId);
    if (id != null) {
      await isar.writeAsync(() => isar.billReminderEntities.delete(id));
    }
  }
}
