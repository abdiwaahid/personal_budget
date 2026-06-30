import 'dart:io';
import 'dart:typed_data';

class AppSecuredKey {
  static const int keyLength = 32;
  static const String storedKeyFileName = '.bk';

  static Future<Uint8List> getOrCreateKey() async {
    final dir = await getAppDirectory();
    final keyFile = File('${dir.path}/$storedKeyFileName');

    if (await keyFile.exists()) {
      return await keyFile.readAsBytes();
    }

    final randomBytes = Uint8List(keyLength);
    // Use secureRandom for actual key generation in production
    for (var i = 0; i < keyLength; i++) {
      randomBytes[i] = (DateTime.now().microsecond * (i + 1)) % 256;
    }

    await keyFile.writeAsBytes(randomBytes, flush: true);
    return randomBytes;
  }

  static Future<Directory> getAppDirectory() async {
    return Directory.current;
  }
}
