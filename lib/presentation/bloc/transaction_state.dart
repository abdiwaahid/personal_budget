part of 'transaction_bloc.dart';

sealed class TransactionState extends Equatable {
  const TransactionState();
  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;

  const TransactionLoaded({
    required this.transactions,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
  });

  List<Transaction> get recentTransactions => transactions.take(20).toList();
  
  List<Transaction> get filteredByType(TransactionType type) {
    return transactions.where((t) => t.type == type).toList();
  }

  @override
  List<Object?> get props => [
    transactions,
    totalIncome,
    totalExpenses,
    netBalance,
  ];
}

class TransactionError extends TransactionState {
  final String message;
  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}
