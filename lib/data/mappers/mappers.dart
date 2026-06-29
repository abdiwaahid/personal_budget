import 'package:isar/isar.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/domain/entities/category.dart';

class CategoryMapper {
  static CategoryEntity toEntity(Category category) {
    return CategoryEntity(
      name: category.name,
      colorHex: category.colorHex,
      icon: category.icon,
      type: category.type,
      isSystem: category.isSystem,
      profileId: category.profileId,
    );
  }

  static Category fromEntity(CategoryEntity entity) {
    return Category(
      id: entity.id.toString(),
      name: entity.name,
      colorHex: entity.colorHex,
      icon: entity.icon,
      type: entity.type,
      profileId: entity.profileId,
      isSystem: entity.isSystem,
    );
  }
}

class TransactionMapper {
  static TransactionEntity toEntity(Transaction transaction) {
    return TransactionEntity(
      title: transaction.title,
      amount: transaction.amount,
      date: transaction.date,
      type: transaction.type,
      notes: transaction.notes,
      receiptImagePath: transaction.receiptImagePath,
      profileId: transaction.profileId,
      categoryId: transaction.categoryId,
    );
  }

  static Transaction fromEntity(TransactionEntity entity) {
    return Transaction(
      id: entity.id.toString(),
      title: entity.title,
      amount: entity.amount,
      date: entity.date,
      type: entity.type,
      notes: entity.notes,
      receiptImagePath: entity.receiptImagePath,
      profileId: entity.profileId,
      categoryId: entity.categoryId,
    );
  }
}

class WalletProfileMapper {
  static WalletProfileEntity toEntity(WalletProfile profile) {
    return WalletProfileEntity(
      id: profile.id,
      name: profile.name,
      type: profile.type,
      createdAt: profile.createdAt,
      isActive: profile.isActive,
    );
  }

  static WalletProfile fromEntity(WalletProfileEntity entity) {
    return WalletProfile(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      createdAt: entity.createdAt,
      isActive: entity.isActive,
    );
  }
}

class BillReminderMapper {
  static BillReminderEntity toEntity(BillReminder reminder) {
    return BillReminderEntity(
      title: reminder.title,
      amount: reminder.amount,
      dayOfMonth: reminder.dayOfMonth,
      isPaid: reminder.isPaid,
      isRecurring: reminder.isRecurring,
      dueDate: reminder.dueDate,
      paidDate: reminder.paidDate,
      profileId: reminder.profileId,
    );
  }

  static BillReminder fromEntity(BillReminderEntity entity) {
    return BillReminder(
      id: entity.id.toString(),
      title: entity.title,
      amount: entity.amount,
      dayOfMonth: entity.dayOfMonth,
      isPaid: entity.isPaid,
      isRecurring: entity.isRecurring,
      dueDate: entity.dueDate,
      paidDate: entity.paidDate,
      profileId: entity.profileId,
    );
  }
}
