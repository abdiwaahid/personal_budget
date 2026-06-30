import 'package:equatable/equatable.dart';
import 'package:personal_budget/domain/entities/transaction.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String colorHex;
  final String icon;
  final TransactionType type;
  final String profileId;
  final bool isSystem;

  const Category({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.icon,
    required this.type,
    required this.profileId,
    this.isSystem = false,
  });

  Category copyWith({
    String? id,
    String? name,
    String? colorHex,
    String? icon,
    TransactionType? type,
    String? profileId,
    bool? isSystem,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      profileId: profileId ?? this.profileId,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  @override
  List<Object?> get props => [id, name, colorHex, icon, type, profileId, isSystem];
}
