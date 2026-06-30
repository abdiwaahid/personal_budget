import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/domain/entities/transaction.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';

class LocalStorageService {
  Future<void> init() async {
    if (kIsWeb) {
      await Hive.initFlutter();
    } else {
      final directory = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(directory.path);
    }

    await Hive.openBox(DbBoxNames.transactions);
    await Hive.openBox(DbBoxNames.categories);
    await Hive.openBox(DbBoxNames.profiles);
    await Hive.openBox(DbBoxNames.bills);

    final profilesBox = Hive.box(DbBoxNames.profiles);
    if (profilesBox.isEmpty) {
      await _seedDefaultProfiles();
    }
  }

  Future<void> close() async {
    await Hive.close();
  }

  Future<void> _seedDefaultProfiles() async {
    final profilesBox = Hive.box(DbBoxNames.profiles);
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

    await profilesBox.put(defaultProfile.id, _profileToMap(defaultProfile));
    await profilesBox.put(businessProfile.id, _profileToMap(businessProfile));
  }

  static Map<String, dynamic> _profileToMap(WalletProfile profile) {
    return {
      'id': profile.id,
      'name': profile.name,
      'type': profile.type.name,
      'createdAt': profile.createdAt.toIso8601String(),
      'isActive': profile.isActive,
    };
  }
}
