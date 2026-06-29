import 'package:equatable/equatable.dart';

enum TransactionType { income, expense }

extension TransactionTypeExtension on TransactionType {
  String get name => toString().split('.').last;
}

enum ProfileType { personal, business }

extension ProfileTypeExtension on ProfileType {
  String get displayName {
    switch (this) {
      case ProfileType.personal:
        return 'Personal';
      case ProfileType.business:
        return 'Business';
    }
  }
}

class Transaction extends Equatable {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String? notes;
  final String? receiptImagePath;
  final String profileId;
  final String categoryId;

  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    this.notes,
    this.receiptImagePath,
    required this.profileId,
    required this.categoryId,
  });

  Transaction copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? date,
    TransactionType? type,
    String? notes,
    String? receiptImagePath,
    String? profileId,
    String? categoryId,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      profileId: profileId ?? this.profileId,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  @override
  List<Object?> get props => [
    id, title, amount, date, type, notes, 
    receiptImagePath, profileId, categoryId
  ];
}
