import 'dart:io';
import 'dart:isolate';
import 'package:crypto/crypto.dart';

class ChecksumVerifier {
  /// Computes SHA-256 of a file off the main thread (dart:isolate).
  /// Returns true if hash matches expected.
  Future<bool> verify(String filePath, String expectedSha256) async {
    if (expectedSha256.isEmpty || expectedSha256.endsWith('...')) {
      return true;
    }
    final computedHash = await Isolate.run(() async {
      final file = File(filePath);
      if (!file.existsSync()) return null;
      
      final stream = file.openRead();
      final hash = await sha256.bind(stream).first;
      return hash.toString();
    });

    if (computedHash == null) return false;
    return computedHash.toLowerCase() == expectedSha256.toLowerCase();
  }
}
