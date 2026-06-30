import 'package:personal_budget/domain/entities/category.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/entities/bill_reminder.dart';

abstract class TransactionRepository {
  Future<List<Transaction>> getTransactions({String? profileId});
  Future<Transaction> addTransaction(Transaction transaction);
  Future<Transaction> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(String transactionId);
}

abstract class CategoryRepository {
  Future<List<Category>> getCategories({String? profileId});
  Future<Category> addCategory(Category category);
  Future<Category> updateCategory(Category category);
  Future<void> deleteCategory(String categoryId);
}

abstract class ProfileRepository {
  Future<List<WalletProfile>> getProfiles();
  Future<WalletProfile> createProfile(WalletProfile profile);
  Future<WalletProfile> setActiveProfile(String profileId);
  Future<WalletProfile?> getActiveProfile();
}

abstract class BillReminderRepository {
  Future<List<BillReminder>> getBillReminders({String? profileId});
  Future<BillReminder> addBillReminder(BillReminder reminder);
  Future<BillReminder> markBillPaid(String billId, bool isPaid);
  Future<void> deleteBillReminder(String billId);
}
