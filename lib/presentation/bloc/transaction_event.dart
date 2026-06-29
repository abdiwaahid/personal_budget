part of 'transaction_bloc.dart';

sealed class TransactionEvent extends Equatable {
  const TransactionEvent();
  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {
  final String profileId;
  const LoadTransactions({required this.profileId});

  @override
  List<Object?> get props => [profileId];
}

class AddTransaction extends TransactionEvent {
  final String profileId;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;

  const AddTransaction({
    required this.profileId,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
  });

  @override
  List<Object?> get props => [profileId, title, amount, type, categoryId];
}

class AddQuickExpense extends AddTransaction {
  const AddQuickExpense({
    required super.profileId,
    required super.title,
    required super.amount,
    required super.categoryId,
  }) : super(type: TransactionType.expense);
}

class UpdateTransaction extends TransactionEvent {
  final Transaction transaction;
  const UpdateTransaction({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransaction extends TransactionEvent {
  final String transactionId;
  final String profileId;

  const DeleteTransaction({
    required this.transactionId,
    required this.profileId,
  });

  @override
  List<Object?> get props => [transactionId, profileId];
}

class SwitchProfile extends TransactionEvent {
  final String profileId;
  const SwitchProfile({required this.profileId});

  @override
  List<Object?> get props => [profileId];
}
