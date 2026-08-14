import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart';

/// A blazing fast, synchronous GGUF metadata parser designed to run in an isolate.
/// It skips tensor data and only extracts the key-value metadata pairs.
Future<Map<String, dynamic>> parseGgufMetadataFast(String filePath) async {
  return await compute(_parseGgufMetadataSync, filePath);
}

Map<String, dynamic> _parseGgufMetadataSync(String filePath) {
  final file = File(filePath);
  final raf = file.openSync(mode: FileMode.read);
  final metadata = <String, dynamic>{};

  try {
    // Read magic 'GGUF'
    final magicBytes = raf.readSync(4);
    if (magicBytes.length < 4 || String.fromCharCodes(magicBytes) != 'GGUF') {
      throw Exception('Not a GGUF file.');
    }

    // version
    _readUint32(raf);
    // tensor count
    _readUint64(raf);
    // kv count
    final kvCount = _readUint64(raf);

    for (int i = 0; i < kvCount; i++) {
      final key = _readString(raf);
      final type = _readUint32(raf);
      metadata[key] = _readValue(raf, type);
    }
  } catch (e) {
    // If it fails to parse fully, return whatever we managed to grab
    debugPrint('GGUF Fast Parse Error: $e');
  } finally {
    raf.closeSync();
  }

  return metadata;
}

int _readUint32(RandomAccessFile raf) {
  final bytes = raf.readSync(4);
  return ByteData.sublistView(bytes).getUint32(0, Endian.little);
}

int _readUint64(RandomAccessFile raf) {
  final bytes = raf.readSync(8);
  return ByteData.sublistView(bytes).getUint64(0, Endian.little);
}

int _readUint16(RandomAccessFile raf) {
  final bytes = raf.readSync(2);
  return ByteData.sublistView(bytes).getUint16(0, Endian.little);
}

double _readFloat32(RandomAccessFile raf) {
  final bytes = raf.readSync(4);
  return ByteData.sublistView(bytes).getFloat32(0, Endian.little);
}

String _readString(RandomAccessFile raf) {
  final length = _readUint64(raf);
  if (length == 0) return '';
  // Prevent OOM from corrupted length
  if (length > 100000000) throw Exception('String too large');
  final bytes = raf.readSync(length);
  return utf8.decode(bytes, allowMalformed: true);
}

dynamic _readValue(RandomAccessFile raf, int type) {
  switch (type) {
    case 0: // UINT8
      return raf.readByteSync();
    case 1: // INT8
      return raf.readByteSync().toSigned(8);
    case 2: // UINT16
      return _readUint16(raf);
    case 3: // INT16
      return _readUint16(raf).toSigned(16);
    case 4: // UINT32
      return _readUint32(raf);
    case 5: // INT32
      return _readUint32(raf).toSigned(32);
    case 6: // FLOAT32
      return _readFloat32(raf);
    case 7: // BOOL
      return raf.readByteSync() != 0;
    case 8: // STRING
      return _readString(raf);
    case 9: // ARRAY
      final arrayType = _readUint32(raf);
      final arrayLength = _readUint64(raf);
      if (arrayLength > 1000000) throw Exception('Array too large');
      
      // If it's a huge array of strings (e.g. tokenizer vocab), we might want to skip or just parse it.
      // We parse it here for completeness, synchronous reading is fast enough.
      final list = [];
      for (var i = 0; i < arrayLength; i++) {
        list.add(_readValue(raf, arrayType));
      }
      return list;
    case 10: // UINT64
      return _readUint64(raf);
    case 11: // INT64
      final bytes = raf.readSync(8);
      return ByteData.sublistView(bytes).getInt64(0, Endian.little);
    case 12: // FLOAT64
      final bytes = raf.readSync(8);
      return ByteData.sublistView(bytes).getFloat64(0, Endian.little);
    default:
      throw Exception('Unknown type: $type');
  }
}
