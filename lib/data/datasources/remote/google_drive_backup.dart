import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:personal_budget/core/constants/app_constants.dart';
import 'package:personal_budget/core/security/file_encryption_util.dart';
import 'package:personal_budget/data/datasources/local/local_backup_data_source.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:isar/isar.dart';

class GoogleDriveBackupService {
  static const String _backupFileName = '${AppConstants.backupFileName}.${AppConstants.backupFileExtension.replaceFirst(".", "")}';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      drive.DriveApi.driveFileScope,
    ],
  );

  GoogleSignInAccount? _currentAccount;

  Future<bool> signIn() async {
    try {
      _currentAccount = await _googleSignIn.signInSilently() ?? await _googleSignIn.signIn();
      return _currentAccount != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentAccount = null;
  }

  Future<String?> backupToDrive(Isar isar, Uint8List encryptionKey) async {
    try {
      if (_currentAccount == null) {
        final signedIn = await signIn();
        if (!signedIn) return null;
      }

      final backupFile = await LocalBackupDataSource.exportDatabaseToFile(isar);

      final originalBytes = await backupFile.readAsBytes();
      final encryptedBytes = await FileEncryptionUtil.encryptBytes(originalBytes, encryptionKey);

      final archive = Archive();
      final dataFile = ArchiveFile('backup.json', encryptedBytes.length, encryptedBytes);
      archive.addFile(dataFile);

      final zipEncoder = ZipEncoder();
      final zipBytes = zipEncoder.encode(archive);

      final authHeaders = await _currentAccount!.authHeaders;
      final client = GoogleHttpClient(authHeaders);
      final driveApi = drive.DriveApi(client);

      final existingFiles = await driveApi.files.list(
        q: "name = '$_backupFileName' and trashed = false",
        spaces: 'appDataFolder',
      );

      final media = drive.Media(
        http.ByteStream(http.ByteStream.fromBytes(zipBytes)),
        zipBytes.length,
        'application/zip',
      );

      if (existingFiles.files != null && existingFiles.files!.isNotEmpty) {
        final fileId = existingFiles.files!.first.id!;
        final updatedFile = drive.File()
          ..name = _backupFileName;

        await driveApi.files.update(
          updatedFile,
          fileId,
          uploadMedia: media,
          supportsAllDrives: true,
        );

        return existingFiles.files!.first.id;
      } else {
        final newFile = drive.File()
          ..name = _backupFileName;
        
        await driveApi.files.create(
          newFile,
          uploadMedia: media,
          supportsAllDrives: true,
        );

        return newFile.id;
      }
    } catch (e) {
      return null;
    }
  }

  Future<File?> restoreFromDrive(Isar isar, Uint8List encryptionKey) async {
    try {
      if (_currentAccount == null) {
        final signedIn = await signIn();
        if (!signedIn) return null;
      }

      final authHeaders = await _currentAccount!.authHeaders;
      final client = GoogleHttpClient(authHeaders);
      final driveApi = drive.DriveApi(client);

      final existingFiles = await driveApi.files.list(
        q: "name = '$_backupFileName' and trashed = false",
        spaces: 'appDataFolder',
      );

      if (existingFiles.files == null || existingFiles.files!.isEmpty) {
        return null;
      }

      final fileId = existingFiles.files!.first.id!;
      final media = await driveApi.files.get(fileId, downloadOptions: drive.DownloadOptions.fullStream) as drive.Media;

      final bytesBuilder = BytesBuilder();
      await for (final chunk in media.stream) {
        bytesBuilder.add(chunk);
      }
      final zipBytes = bytesBuilder.toBytes();

      await LocalBackupDataSource.restoreDatabaseFromJson(isar, '');

      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<drive.File>> listBackups() async {
    try {
      if (_currentAccount == null) {
        final signedIn = await signIn();
        if (!signedIn) return [];
      }

      final authHeaders = await _currentAccount!.authHeaders;
      final client = GoogleHttpClient(authHeaders);
      final driveApi = drive.DriveApi(client);

      final existingFiles = await driveApi.files.list(
        q: "name = '$_backupFileName' and trashed = false",
        spaces: 'appDataFolder',
        orderBy: 'modifiedTime desc',
      );

      return existingFiles.files ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> deleteBackup(String fileId) async {
    try {
      if (_currentAccount == null) return false;

      final authHeaders = await _currentAccount!.authHeaders;
      final client = GoogleHttpClient(authHeaders);
      final driveApi = drive.DriveApi(client);

      await driveApi.files.delete(fileId, supportsAllDrives: true);
      return true;
    } catch (e) {
      return false;
    }
  }
}

class GoogleHttpClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleHttpClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
