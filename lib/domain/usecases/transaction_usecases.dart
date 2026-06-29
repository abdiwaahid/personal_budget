import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/repositories/transaction_repository.dart';

class FilteredTransactionsParams extends Equatable {
  final String profileId;
  final TransactionType? typeFilter;
  final DateTime? startDate;
  final DateTime? endDate;

  const FilteredTransactionsParams({
    required this.profileId,
    this.typeFilter,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [profileId, typeFilter, startDate, endDate];
}

class CashFlowParams extends Equatable {
  final String profileId;
  final int days;

  const CashFlowParams({required this.profileId, this.days = 30});

  @override
  List<Object?> get props => [profileId, days];
}

class FilteredTransactionsUseCase {
  final TransactionRepository repository;

  FilteredTransactionsUseCase(this.repository);

  Future<List<Transaction>> call(FilteredTransactionsParams params) async {
    final transactions = await repository.getTransactions(profileId: params.profileId);

    return transactions.where((t) {
      if (params.typeFilter != null && t.type != params.typeFilter) return false;
      if (params.startDate != null && t.date.isBefore(params.startDate!)) return false;
      if (params.endDate != null && t.date.isAfter(params.endDate!)) return false;
      return true;
    }).toList();
  }
}

class CashFlowUseCase {
  final TransactionRepository repository;

  CashFlowUseCase(this.repository);

  Future<CashFlowResult> call(CashFlowParams params) async {
    final startDate = DateTime.now().subtract(Duration(days: params.days));
    final transactions = await repository.getTransactions(profileId: params.profileId);

    final filtered = transactions.where((t) => 
      t.date.isAfter(startDate) || t.date.isAtSameMomentAs(startDate)
    ).toList();

    double totalIncome = 0;
    double totalExpenses = 0;
    
    for (final t in filtered) {
      if (t.type == TransactionType.income) {
        totalIncome += t.amount;
      } else {
        totalExpenses += t.amount;
      }
    }

    final dailyData = <String, double>{};
    for (final t in filtered) {
      final dateKey = DateFormat('yyyy-MM-dd').format(t.date);
      if (t.type == TransactionType.expense) {
        dailyData[dateKey] = (dailyData[dateKey] ?? 0) + t.amount;
      }
    }

    return CashFlowResult(
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      netBalance: totalIncome - totalExpenses,
      dailyExpenses: dailyData,
    );
  }
}

class CashFlowResult {
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;
  final Map<String, double> dailyExpenses;

  CashFlowResult({
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    required this.dailyExpenses,
  });
}
