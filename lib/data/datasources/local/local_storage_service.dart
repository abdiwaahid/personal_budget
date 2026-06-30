import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_budget/core/constants/app_constants.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';

class LocalStorageService {
  Isar? _isar;

  Isar? get isar => _isar;

  Future<Isar> initIsar() async {
    if (_isar != null) return _isar!;

    final directory = await getApplicationDocumentsDirectory();
    final Isar isar = await Isar.open(
      [
        TransactionEntitySchema,
        CategoryEntitySchema,
        WalletProfileEntitySchema,
        BillReminderEntitySchema,
      ],
      directory: directory.path,
      name: AppConstants.isarDatabaseName,
    );

    _isar = isar;

    final profiles = await isar.walletProfileEntities.count();
    if (profiles == 0) {
      await _seedDefaultProfiles(isar);
    }

    return isar;
  }

  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }

  Future<void> _seedDefaultProfiles(Isar isar) async {
    final defaultProfile = WalletProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Personal',
      type: ProfileType.personal,
      createdAt: DateTime.now(),
      isActive: true,
    );

    final businessProfile = WalletProfile(
      id: '${DateTime.now().millisecondsSinceEpoch + 1}',
      name: 'Business',
      type: ProfileType.business,
      createdAt: DateTime.now(),
      isActive: false,
    );

    await isar.writeTxn(() async {
      await isar.walletProfileEntities.add(defaultProfile);
      await isar.walletProfileEntities.add(businessProfile);
    });
  }
}
