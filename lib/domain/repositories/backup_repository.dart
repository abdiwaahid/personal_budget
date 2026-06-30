import 'package:personal_budget/domain/entities/backup_metadata.dart';

abstract class BackupRepository {
  Future<bool> isSignedIn();
  Future<void> signIn();
  Future<void> signOut();
  Future<bool> backupToDrive();
  Future<void> restoreFromDrive();
  Future<List<BackupMetadata>> listBackups();
  Future<bool> deleteBackup(String fileId);
}
