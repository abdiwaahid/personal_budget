import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:personal_budget/core/security/file_encryption_util.dart';
import 'package:personal_budget/core/security/app_secured_key.dart';

class ReceiptCameraService {
  static final ImagePicker _imagePicker = ImagePicker();

  static Future<File?> pickAndEncryptImage(
    BuildContext context,
    String transactionId,
  ) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile == null) return null;

      final File imageFile = File(pickedFile.path);
      final Uint8List imageBytes = await imageFile.readAsBytes();

      final Uint8List key = await AppSecuredKey.getOrCreateKey();
      final Uint8List encryptedBytes = await FileEncryptionUtil.encryptBytes(
        imageBytes,
        key,
      );

      final receiptsDir = Directory('${Directory.current.path}/receipts');
      if (!await receiptsDir.exists()) {
        await receiptsDir.create(recursive: true);
      }

      final encryptedPath = '${receiptsDir.path}/$transactionId.enc';
      final encryptedFile = File(encryptedPath);
      await encryptedFile.writeAsBytes(encryptedBytes, flush: true);

      await imageFile.delete();

      return encryptedFile;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save receipt: $e')),
        );
      }
      return null;
    }
  }

  static Future<File?> pickFromGallery(
    BuildContext context,
    String transactionId,
  ) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile == null) return null;

      final File imageFile = File(pickedFile.path);
      final Uint8List imageBytes = await imageFile.readAsBytes();

      final Uint8List key = await AppSecuredKey.getOrCreateKey();
      final Uint8List encryptedBytes = await FileEncryptionUtil.encryptBytes(
        imageBytes,
        key,
      );

      final receiptsDir = Directory('${Directory.current.path}/receipts');
      if (!await receiptsDir.exists()) {
        await receiptsDir.create(recursive: true);
      }

      final encryptedPath = '${receiptsDir.path}/$transactionId.enc';
      final encryptedFile = File(encryptedPath);
      await encryptedFile.writeAsBytes(encryptedBytes, flush: true);

      await imageFile.delete();

      return encryptedFile;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save receipt: $e')),
        );
      }
      return null;
    }
  }

  static Future<Uint8List?> decryptImage(String encryptedPath) async {
    try {
      final encryptedFile = File(encryptedPath);
      if (!await encryptedFile.exists()) return null;

      final Uint8List encryptedBytes = await encryptedFile.readAsBytes();
      final Uint8List key = await AppSecuredKey.getOrCreateKey();
      
      return await FileEncryptionUtil.decryptBytes(encryptedBytes, key);
    } catch (e) {
      return null;
    }
  }

  static Future<void> deleteReceipt(String encryptedPath) async {
    try {
      final file = File(encryptedPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Silently handle
    }
  }
}
