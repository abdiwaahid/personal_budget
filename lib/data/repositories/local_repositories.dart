import 'package:hive_flutter/hive_flutter.dart';
import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/repositories/transaction_repository.dart';
import 'package:uuid/uuid.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final Box box;
  TransactionRepositoryImpl(this.box);

  @override
  Future<List<Transaction>> getTransactions({String? profileId}) async {
    final items = box.values.where((e) {
      if (profileId != null && e is Map && e['profileId'] != profileId) return false;
      return true;
    }).toList();

    final transactions = items.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return Transaction(
        id: map['id'] as String,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        type: TransactionType.values.firstWhere(
          (v) => v.name == map['type'],
          orElse: () => TransactionType.expense,
        ),
        notes: map['notes'] as String?,
        receiptImagePath: map['receiptImagePath'] as String?,
        profileId: map['profileId'] as String,
        categoryId: map['categoryId'] as String,
      );
    }).toList();

    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions;
  }

  @override
  Future<Transaction> addTransaction(Transaction transaction) async {
    final id = const Uuid().v4();
    final t = transaction.copyWith(id: id);
    await box.put(id, _transactionToMap(t));
    return t;
  }

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    await box.put(transaction.id, _transactionToMap(transaction));
    return transaction;
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    await box.delete(transactionId);
  }

  static Map<String, dynamic> _transactionToMap(Transaction t) {
    return {
      'id': t.id,
      'title': t.title,
      'amount': t.amount,
      'date': t.date.toIso8601String(),
      'type': t.type.name,
      'notes': t.notes,
      'receiptImagePath': t.receiptImagePath,
      'profileId': t.profileId,
      'categoryId': t.categoryId,
    };
  }
}

class CategoryRepositoryImpl implements CategoryRepository {
  final Box box;
  CategoryRepositoryImpl(this.box);

  @override
  Future<List<Category>> getCategories({String? profileId}) async {
    final items = box.values.where((e) {
      if (profileId != null && e is Map && e['profileId'] != profileId) return false;
      return true;
    }).toList();

    return items.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return Category(
        id: map['id'] as String,
        name: map['name'] as String,
        colorHex: map['colorHex'] as String,
        icon: map['icon'] as String,
        type: TransactionType.values.firstWhere(
          (v) => v.name == map['type'],
          orElse: () => TransactionType.expense,
        ),
        profileId: map['profileId'] as String,
        isSystem: map['isSystem'] as bool? ?? false,
      );
    }).toList();
  }

  @override
  Future<Category> addCategory(Category category) async {
    final id = const Uuid().v4();
    final c = category.copyWith(id: id);
    await box.put(id, _categoryToMap(c));
    return c;
  }

  @override
  Future<Category> updateCategory(Category category) async {
    await box.put(category.id, _categoryToMap(category));
    return category;
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await box.delete(categoryId);
  }

  static Map<String, dynamic> _categoryToMap(Category c) {
    return {
      'id': c.id,
      'name': c.name,
      'colorHex': c.colorHex,
      'icon': c.icon,
      'type': c.type.name,
      'isSystem': c.isSystem,
      'profileId': c.profileId,
    };
  }
}

class ProfileRepositoryImpl implements ProfileRepository {
  final Box box;
  ProfileRepositoryImpl(this.box);

  @override
  Future<List<WalletProfile>> getProfiles() async {
    return box.values.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return WalletProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        type: ProfileType.values.firstWhere(
          (v) => v.name == map['type'],
          orElse: () => ProfileType.personal,
        ),
        createdAt: DateTime.parse(map['createdAt'] as String),
        isActive: map['isActive'] as bool,
      );
    }).toList();
  }

  @override
  Future<WalletProfile> createProfile(WalletProfile profile) async {
    final id = const Uuid().v4();
    final p = profile.copyWith(id: id);
    await box.put(id, _profileToMap(p));
    return p;
  }

  @override
  Future<WalletProfile> setActiveProfile(String profileId) async {
    for (final key in box.keys) {
      final map = Map<String, dynamic>.from(box.get(key) as Map);
      final isActive = map['id'] == profileId;
      map['isActive'] = isActive;
      await box.put(key, map);
    }

    final active = await getActiveProfile();
    if (active != null) return active;

    final fallback = await getProfiles();
    if (fallback.isNotEmpty) return fallback.first;

    throw Exception('No profile found');
  }

  @override
  Future<WalletProfile?> getActiveProfile() async {
    for (final e in box.values) {
      final map = Map<String, dynamic>.from(e as Map);
      if (map['isActive'] == true) {
        return WalletProfile(
          id: map['id'] as String,
          name: map['name'] as String,
          type: ProfileType.values.firstWhere(
            (v) => v.name == map['type'],
            orElse: () => ProfileType.personal,
          ),
          createdAt: DateTime.parse(map['createdAt'] as String),
          isActive: map['isActive'] as bool,
        );
      }
    }
    return null;
  }

  static Map<String, dynamic> _profileToMap(WalletProfile p) {
    return {
      'id': p.id,
      'name': p.name,
      'type': p.type.name,
      'createdAt': p.createdAt.toIso8601String(),
      'isActive': p.isActive,
    };
  }
}

class BillReminderRepositoryImpl implements BillReminderRepository {
  final Box box;
  BillReminderRepositoryImpl(this.box);

  @override
  Future<List<BillReminder>> getBillReminders({String? profileId}) async {
    final items = box.values.where((e) {
      if (profileId != null && e is Map && e['profileId'] != profileId) return false;
      return true;
    }).toList();

    final reminders = items.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return BillReminder(
        id: map['id'] as String,
        title: map['title'] as String,
        amount: (map['amount'] as num).toDouble(),
        dayOfMonth: map['dayOfMonth'] as int,
        isPaid: map['isPaid'] as bool? ?? false,
        isRecurring: map['isRecurring'] as bool? ?? true,
        dueDate: DateTime.parse(map['dueDate'] as String),
        paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate'] as String) : null,
        profileId: map['profileId'] as String,
      );
    }).toList();

    reminders.sort((a, b) => a.dayOfMonth.compareTo(b.dayOfMonth));
    return reminders;
  }

  @override
  Future<BillReminder> addBillReminder(BillReminder reminder) async {
    final id = const Uuid().v4();
    final r = reminder.copyWith(id: id);
    await box.put(id, _billToMap(r));
    return r;
  }

  @override
  Future<BillReminder> markBillPaid(String billId, bool isPaid) async {
    final map = Map<String, dynamic>.from(box.get(billId) as Map);
    map['isPaid'] = isPaid;
    map['paidDate'] = isPaid ? DateTime.now().toIso8601String() : null;
    await box.put(billId, map);

    return BillReminder(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      dayOfMonth: map['dayOfMonth'] as int,
      isPaid: map['isPaid'] as bool,
      isRecurring: map['isRecurring'] as bool,
      dueDate: DateTime.parse(map['dueDate'] as String),
      paidDate: map['paidDate'] != null ? DateTime.parse(map['paidDate'] as String) : null,
      profileId: map['profileId'] as String,
    );
  }

  @override
  Future<void> deleteBillReminder(String billId) async {
    await box.delete(billId);
  }

  static Map<String, dynamic> _billToMap(BillReminder r) {
    return {
      'id': r.id,
      'title': r.title,
      'amount': r.amount,
      'dayOfMonth': r.dayOfMonth,
      'isPaid': r.isPaid,
      'isRecurring': r.isRecurring,
      'dueDate': r.dueDate.toIso8601String(),
      'paidDate': r.paidDate?.toIso8601String(),
      'profileId': r.profileId,
    };
  }
}
