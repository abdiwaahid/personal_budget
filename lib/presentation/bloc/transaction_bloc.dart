import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/usecases/transaction_usecases.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final FilteredTransactionsUseCase _filterUseCase;
  final CashFlowUseCase _cashFlowUseCase;

  TransactionBloc(
    this._filterUseCase,
    this._cashFlowUseCase,
  ) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<AddQuickExpense>(_onAddQuickExpense);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<SwitchProfile>(_onSwitchProfile);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    
    try {
      final result = await _filterUseCase.call(
        FilteredTransactionsParams(profileId: event.profileId),
      );
      
      final cashFlow = await _cashFlowUseCase.call(
        CashFlowParams(profileId: event.profileId),
      );

      emit(TransactionLoaded(
        transactions: result,
        totalIncome: cashFlow.totalIncome,
        totalExpenses: cashFlow.totalExpenses,
        netBalance: cashFlow.netBalance,
      ));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final t = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: event.title,
        amount: event.amount,
        date: DateTime.now(),
        type: event.type,
        profileId: event.profileId,
        categoryId: event.categoryId,
      );

      final result = await _filterUseCase.repository.addTransaction(t);
      add(LoadTransactions(profileId: event.profileId));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAddQuickExpense(
    AddQuickExpense event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final t = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: event.title,
        amount: event.amount,
        date: DateTime.now(),
        type: TransactionType.expense,
        profileId: event.profileId,
        categoryId: event.categoryId,
      );

      final result = await _filterUseCase.repository.addTransaction(t);
      add(LoadTransactions(profileId: event.profileId));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _filterUseCase.repository.deleteTransaction(event.transactionId);
      add(LoadTransactions(profileId: event.profileId));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _filterUseCase.repository.updateTransaction(event.transaction);
      add(LoadTransactions(profileId: event.transaction.profileId));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onSwitchProfile(
    SwitchProfile event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    add(LoadTransactions(profileId: event.profileId));
  }
}
