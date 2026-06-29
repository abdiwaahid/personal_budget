import 'package:googleapis/drive/v3.dart' as drive;
import 'package:personal_budget/domain/entities/transaction.dart';

class BackupMetadata {
  final String fileId;
  final String fileName;
  final DateTime modifiedTime;
  final int size;

  BackupMetadata({
    required this.fileId,
    required this.fileName,
    required this.modifiedTime,
    required this.size,
  });

  factory BackupMetadata.fromDriveFile(drive.File file) {
    return BackupMetadata(
      fileId: file.id ?? '',
      fileName: file.name ?? '',
      modifiedTime: file.modifiedTime ?? DateTime.now(),
      size: int.tryParse(file.size ?? '0') ?? 0,
    );
  }
}
