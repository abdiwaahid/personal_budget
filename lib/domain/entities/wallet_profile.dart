import 'package:equatable/equatable.dart';
import 'package:personal_budget/domain/entities/transaction.dart';

class WalletProfile extends Equatable {
  final String id;
  final String name;
  final ProfileType type;
  final DateTime createdAt;
  final bool isActive;

  const WalletProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.createdAt,
    this.isActive = false,
  });

  WalletProfile copyWith({
    String? id,
    String? name,
    ProfileType? type,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return WalletProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [id, name, type, createdAt, isActive];
}
