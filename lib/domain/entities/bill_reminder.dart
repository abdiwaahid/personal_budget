import 'package:equatable/equatable.dart';

class BillReminder extends Equatable {
  final String id;
  final String title;
  final double amount;
  final int dayOfMonth;
  final bool isPaid;
  final bool isRecurring;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String profileId;

  const BillReminder({
    required this.id,
    required this.title,
    required this.amount,
    required this.dayOfMonth,
    this.isPaid = false,
    this.isRecurring = true,
    required this.dueDate,
    this.paidDate,
    required this.profileId,
  });

  BillReminder copyWith({
    String? id,
    String? title,
    double? amount,
    int? dayOfMonth,
    bool? isPaid,
    bool? isRecurring,
    DateTime? dueDate,
    DateTime? paidDate,
    String? profileId,
  }) {
    return BillReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      isPaid: isPaid ?? this.isPaid,
      isRecurring: isRecurring ?? this.isRecurring,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      profileId: profileId ?? this.profileId,
    );
  }

  @override
  List<Object?> get props => [
    id, title, amount, dayOfMonth, isPaid, isRecurring, dueDate, paidDate, profileId
  ];
}
