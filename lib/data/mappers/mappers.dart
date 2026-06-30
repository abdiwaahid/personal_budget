import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';

class CategoryMapper {
  static Map<String, dynamic> toMap(Category category) {
    return {
      'id': category.id,
      'name': category.name,
      'colorHex': category.colorHex,
      'icon': category.icon,
      'type': category.type.name,
      'isSystem': category.isSystem,
      'profileId': category.profileId,
    };
  }

  static Category fromMap(Map<String, dynamic> map) {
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
  }
}

class TransactionMapper {
  static Map<String, dynamic> toMap(Transaction t) {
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

  static Transaction fromMap(Map<String, dynamic> map) {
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
  }
}

class WalletProfileMapper {
  static Map<String, dynamic> toMap(WalletProfile p) {
    return {
      'id': p.id,
      'name': p.name,
      'type': p.type.name,
      'createdAt': p.createdAt.toIso8601String(),
      'isActive': p.isActive,
    };
  }

  static WalletProfile fromMap(Map<String, dynamic> map) {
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

class BillReminderMapper {
  static Map<String, dynamic> toMap(BillReminder r) {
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

  static BillReminder fromMap(Map<String, dynamic> map) {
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
  }
}
