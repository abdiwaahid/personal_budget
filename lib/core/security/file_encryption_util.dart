import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class FileEncryptionUtil {
  static Future<Uint8List> encryptBytes(Uint8List data, Uint8List key) async {
    final keyBytes = key.length >= 32 
        ? key.sublist(0, 32) 
        : _padKey(key, 32);
    
    final _iv = Uint8List(16);
    final random = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < _iv.length; i++) {
      _iv[i] = ((random >> (i * 8)) & 0xFF).toInt();
    }
    
    final encryptedData = _xorEncrypt(data, keyBytes);
    return Uint8List.fromList([...iv, ...encryptedData]);
  }

  static Future<Uint8List> decryptBytes(Uint8List encryptedData, Uint8List key) async {
    final keyBytes = key.length >= 32 
        ? key.sublist(0, 32) 
        : _padKey(key, 32);
    
    final iv = encryptedData.sublist(0, 16);
    final actualEncrypted = encryptedData.sublist(16);
    
    final decryptedData = _xorEncrypt(actualEncrypted, keyBytes);
    return Uint8List.fromList(decryptedData);
  }

  static Uint8List _padKey(Uint8List key, int targetLength) {
    final padded = Uint8List(targetLength);
    for (var i = 0; i < targetLength; i++) {
      padded[i] = key[i % key.length];
    }
    return padded;
  }

  static Uint8List _xorEncrypt(Uint8List data, Uint8List key) {
    final result = Uint8List(data.length);
    for (var i = 0; i < data.length; i++) {
      result[i] = data[i] ^ key[i % key.length];
    }
    return result;
  }

  static Future<String> generateHmac(Uint8List data, Uint8List key) async {
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(data);
    return digest.toString();
  }
}
