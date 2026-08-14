import 'dart:convert';
import 'dart:typed_data';
import 'package:png_chunks_extract/png_chunks_extract.dart';

class Crc32 {
  static final List<int> _table = List<int>.generate(256, (i) {
    var c = i;
    for (var k = 0; k < 8; k++) {
      if ((c & 1) != 0) {
        c = 0xedb88320 ^ (c >>> 1);
      } else {
        c = c >>> 1;
      }
    }
    return c;
  });

  static int calculate(List<int> bytes) {
    var crc = 0xffffffff;
    for (final b in bytes) {
      crc = _table[(crc ^ b) & 0xff] ^ (crc >>> 8);
    }
    return crc ^ 0xffffffff;
  }
}

class PngCardParser {
  PngCardParser._();

  /// Extracts the base64-encoded character JSON metadata from a PNG file.
  static String? extractMetadata(Uint8List pngBytes) {
    // Try ccv3 first, then chara
    String? rawText = _extractTextChunk(pngBytes, 'ccv3') ?? 
                      _extractTextChunk(pngBytes, 'chara');
    if (rawText == null) return null;

    // Remove any potential whitespace
    rawText = rawText.trim();

    // Check if it's base64 encoded
    try {
      return utf8.decode(base64.decode(rawText));
    } catch (_) {
      // Fallback: check if the raw text is already valid JSON
      if (rawText.startsWith('{') && rawText.endsWith('}')) {
        return rawText;
      }
    }
    return null;
  }

  /// Inserts a new character metadata payload into the PNG image bytes.
  static Uint8List insertMetadata(Uint8List pngBytes, String keyword, String jsonString) {
    final base64Payload = base64.encode(utf8.encode(jsonString));
    
    // 1. Build chunk data: keyword + 0x00 + base64Payload
    final keyBytes = utf8.encode(keyword);
    final payloadBytes = utf8.encode(base64Payload);
    final chunkData = Uint8List(keyBytes.length + 1 + payloadBytes.length);
    chunkData.setRange(0, keyBytes.length, keyBytes);
    chunkData[keyBytes.length] = 0;
    chunkData.setRange(keyBytes.length + 1, chunkData.length, payloadBytes);

    // 2. Build the chunk name bytes: 'tEXt'
    final nameBytes = utf8.encode('tEXt');

    // 3. Calculate CRC over Name + Data
    final crcInput = Uint8List(nameBytes.length + chunkData.length);
    crcInput.setRange(0, nameBytes.length, nameBytes);
    crcInput.setRange(nameBytes.length, crcInput.length, chunkData);
    final crc = Crc32.calculate(crcInput);

    // 4. Create the final chunk bytes: Length (4 bytes) + Name (4 bytes) + Data + CRC (4 bytes)
    final chunkLength = chunkData.length;
    final fullChunk = ByteData(4 + 4 + chunkLength + 4);
    fullChunk.setUint32(0, chunkLength, Endian.big);
    fullChunk.setUint8(4, nameBytes[0]);
    fullChunk.setUint8(5, nameBytes[1]);
    fullChunk.setUint8(6, nameBytes[2]);
    fullChunk.setUint8(7, nameBytes[3]);
    for (int i = 0; i < chunkLength; i++) {
      fullChunk.setUint8(8 + i, chunkData[i]);
    }
    fullChunk.setUint32(8 + chunkLength, crc, Endian.big);

    // 5. Parse and rebuild PNG chunks
    final chunks = extractChunks(pngBytes);
    final builder = BytesBuilder();
    
    // Write PNG signature
    builder.add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

    bool writtenText = false;
    for (final c in chunks) {
      final name = c['name'] as String;
      final data = c['data'] as Uint8List;

      // Skip old duplicate metadata chunks
      if (name == 'tEXt') {
        int nullIdx = data.indexOf(0);
        if (nullIdx != -1) {
          final key = utf8.decode(data.sublist(0, nullIdx));
          if (key == 'chara' || key == 'ccv3') {
            continue; // Exclude legacy chunk to overwrite
          }
        }
      }

      // Reconstruct standard chunk
      final cLength = data.length;
      final cNameBytes = utf8.encode(name);
      final cCrcInput = Uint8List(cNameBytes.length + data.length);
      cCrcInput.setRange(0, cNameBytes.length, cNameBytes);
      cCrcInput.setRange(cNameBytes.length, cCrcInput.length, data);
      final cCrc = Crc32.calculate(cCrcInput);

      final cBytes = ByteData(4 + 4 + cLength + 4);
      cBytes.setUint32(0, cLength, Endian.big);
      cBytes.setUint8(4, cNameBytes[0]);
      cBytes.setUint8(5, cNameBytes[1]);
      cBytes.setUint8(6, cNameBytes[2]);
      cBytes.setUint8(7, cNameBytes[3]);
      for (int i = 0; i < cLength; i++) {
        cBytes.setUint8(8 + i, data[i]);
      }
      cBytes.setUint32(8 + cLength, cCrc, Endian.big);

      builder.add(cBytes.buffer.asUint8List());

      // Write new metadata chunk immediately after IHDR
      if (name == 'IHDR' && !writtenText) {
        builder.add(fullChunk.buffer.asUint8List());
        writtenText = true;
      }
    }

    return builder.toBytes();
  }

  static String? _extractTextChunk(Uint8List pngBytes, String keyword) {
    try {
      final chunks = extractChunks(pngBytes);
      for (final chunk in chunks) {
        if (chunk['name'] == 'tEXt') {
          final data = chunk['data'] as Uint8List;
          int nullIdx = data.indexOf(0);
          if (nullIdx != -1) {
            final key = utf8.decode(data.sublist(0, nullIdx));
            if (key == keyword) {
              final textBytes = data.sublist(nullIdx + 1);
              return utf8.decode(textBytes);
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }
}
