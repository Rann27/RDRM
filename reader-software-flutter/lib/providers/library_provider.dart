import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../services/api_service.dart';
import '../services/reader_drm_service.dart';

class LibraryProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _localFiles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get localFiles => _localFiles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  LibraryProvider() {
    loadLocalFiles();
  }

  Future<void> loadLocalFiles() async {
    _isLoading = true;
    notifyListeners();

    try {
      final directory = await getApplicationDocumentsDirectory();
      final libraryDir = Directory(path.join(directory.path, 'library'));

      if (!await libraryDir.exists()) {
        await libraryDir.create(recursive: true);
      }

      final files = libraryDir
          .listSync()
          .where((e) =>
              e is File &&
              (e.path.endsWith('.rbook') || e.path.endsWith('.rvid')))
          .map((e) => e as File)
          .toList();

      _localFiles = [];
      for (final file in files) {
        try {
          final info = await ReaderDRMService.getDRMFileInfo(file);
          print('📁 Loaded file: ${path.basename(file.path)}');
          print(
              '   Type: ${info['file_type']}, Product ID: ${info['product_id']}');
          _localFiles.add({
            'file': file,
            'info': info,
          });
        } catch (e) {
          print('⚠️ Failed to load ${path.basename(file.path)}: $e');
        }
      }

      print('📊 Total files loaded: ${_localFiles.length}');
      print('   Ebooks: ${ebooks.length}, Videos: ${videos.length}');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load files: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> importFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['rbook', 'rvid'],
      );

      if (result != null && result.files.single.path != null) {
        final sourceFile = File(result.files.single.path!);
        final directory = await getApplicationDocumentsDirectory();
        final libraryDir = Directory(path.join(directory.path, 'library'));

        if (!await libraryDir.exists()) {
          await libraryDir.create(recursive: true);
        }

        final targetPath = path.join(
          libraryDir.path,
          path.basename(sourceFile.path),
        );

        await sourceFile.copy(targetPath);
        await loadLocalFiles();
      }
    } catch (e) {
      _errorMessage = 'Failed to import file: $e';
      notifyListeners();
    }
  }

  Future<bool> canAccessFile(int productId) async {
    return await _apiService.checkAccess(productId);
  }

  Future<Uint8List?> decryptFile(
    File drmFile,
    Function(double)? onProgress,
  ) async {
    try {
      // Get file info
      final info = await ReaderDRMService.getDRMFileInfo(drmFile);
      final productId = info['product_id'] as int;

      print('📖 Attempting to decrypt file...');
      print('   Product ID: $productId');

      // Check access
      final hasAccess = await _apiService.checkAccess(productId);
      if (!hasAccess) {
        _errorMessage =
            'Access denied!\n\nProduct ID: $productId\n\nPlease check:\n1. Are you logged in?\n2. Do you have access to this product?\n3. Is the grant still valid?';
        notifyListeners();
        return null;
      }

      print('✅ Access granted, getting decryption key...');

      // Get decryption key from server
      final keyData = await _apiService.getDecryptionKey(productId);
      final keyBase64 = keyData['drm_key'] as String;
      print('🔑 Key Base64: $keyBase64');
      final decryptionKey = base64Decode(keyBase64);
      print('🔑 Key Length: ${decryptionKey.length} bytes');

      print('✅ Decryption key received, decrypting file...');

      // Decrypt file
      final decryptedData = await ReaderDRMService.decryptFile(
        drmFile: drmFile,
        decryptionKey: Uint8List.fromList(decryptionKey),
        onProgress: onProgress,
      );

      print('✅ File decrypted successfully!');

      // Log access
      final fileType = info['file_type'] as String;
      if (fileType == 'ebook') {
        await _apiService.logRead(productId);
      } else {
        await _apiService.logPlay(productId);
      }

      return decryptedData;
    } catch (e) {
      print('❌ Decryption error: $e');
      _errorMessage = 'Failed to decrypt file:\n\n$e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteFile(Map<String, dynamic> fileData) async {
    try {
      final file = fileData['file'] as File;

      // Delete physical file
      if (await file.exists()) {
        await file.delete();
        print('🗑️ Deleted file: ${path.basename(file.path)}');
      }

      // Remove from list
      _localFiles.remove(fileData);
      notifyListeners();

      return true;
    } catch (e) {
      print('❌ Failed to delete file: $e');
      _errorMessage = 'Failed to delete file: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  List<Map<String, dynamic>> get ebooks =>
      _localFiles.where((f) => f['info']['file_type'] == 'ebook').toList();

  List<Map<String, dynamic>> get videos =>
      _localFiles.where((f) => f['info']['file_type'] == 'video').toList();
}
