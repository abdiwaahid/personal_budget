import 'package:isar/isar.dart';
import 'package:personal_budget/data/datasources/remote/google_drive_backup.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/domain/entities/backup_metadata.dart';
import 'package:personal_budget/domain/repositories/backup_repository.dart';
import 'package:personal_budget/core/security/file_encryption_util.dart';

class BackupRepositoryImpl implements BackupRepository {
  final GoogleDriveBackupService _backupService;

  BackupRepositoryImpl(this._backupService);

  @override
  Future<bool> isSignedIn() async {
    return _backupService._currentAccount != null;
  }

  @override
  Future<void> signIn() async {
    await _backupService.signIn();
  }

  @override
  Future<void> signOut() async {
    await _backupService.signOut();
  }

  @override
  Future<bool> backupToDrive(Isar isar) async {
    final key = await _getOrCreateBackupKey();
    final result = await _backupService.backupToDrive(isar, key);
    return result != null;
  }

  @override
  Future<void> restoreFromDrive(Isar isar) async {
    final key = await _getOrCreateBackupKey();
    await _backupService.restoreFromDrive(isar, key);
  }

  @override
  Future<List<BackupMetadata>> listBackups() async {
    final files = await _backupService.listBackups();
    return files.map((f) => BackupMetadata.fromDriveFile(f)).toList();
  }

  @override
  Future<bool> deleteBackup(String fileId) async {
    return await _backupService.deleteBackup(fileId);
  }

  Future<Uint8List> _getOrCreateBackupKey() async {
    return Uint8List(32);
  }
}
