import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';

class FileUtils {
  FileUtils._();

  static Directory? _documentsDir;

  /// Initializes directory structure in the user's Documents folder.
  /// Needs to be called at application startup.
  static Future<void> initializeDirectories() async {
    final docsDir = await getDocumentsDirectory();
    
    // Create folders defined in AppConstants
    await Directory(p.join(docsDir.path, AppConstants.modelsDir)).create(recursive: true);
    await Directory(p.join(docsDir.path, AppConstants.charactersDir)).create(recursive: true);
    await Directory(p.join(docsDir.path, AppConstants.lorebooksDir)).create(recursive: true);
    await Directory(p.join(docsDir.path, AppConstants.chatsDir)).create(recursive: true);
    await Directory(p.join(docsDir.path, AppConstants.exportsDir)).create(recursive: true);
  }

  /// Gets the platform-specific documents directory.
  static Future<Directory> getDocumentsDirectory() async {
    if (_documentsDir != null) return _documentsDir!;
    
    if (Platform.isAndroid) {
      // Use Android/data/com.example.private_tavern/files directory
      // which is directly accessible when plugging the phone into a PC via USB.
      final extDir = await getExternalStorageDirectory();
      if (extDir != null) {
        _documentsDir = extDir;
        return _documentsDir!;
      }
    }
    
    // Fallback/standard for Windows, iOS, macOS
    _documentsDir = await getApplicationDocumentsDirectory();
    return _documentsDir!;
  }

  /// Gets path to the Models directory.
  static Future<Directory> getModelsDirectory() async {
    final docs = await getDocumentsDirectory();
    return Directory(p.join(docs.path, AppConstants.modelsDir));
  }

  /// Gets path to the Characters directory.
  static Future<Directory> getCharactersDirectory() async {
    final docs = await getDocumentsDirectory();
    return Directory(p.join(docs.path, AppConstants.charactersDir));
  }

  /// Gets path to the Lorebooks directory.
  static Future<Directory> getLorebooksDirectory() async {
    final docs = await getDocumentsDirectory();
    return Directory(p.join(docs.path, AppConstants.lorebooksDir));
  }

  /// Gets path to the Chats directory.
  static Future<Directory> getChatsDirectory() async {
    final docs = await getDocumentsDirectory();
    return Directory(p.join(docs.path, AppConstants.chatsDir));
  }

  /// Gets path to the Exports directory.
  static Future<Directory> getExportsDirectory() async {
    final docs = await getDocumentsDirectory();
    return Directory(p.join(docs.path, AppConstants.exportsDir));
  }
}
