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
          _localFiles.add({
            'file': file,
            'info': info,
          });
        } catch (e) {
          // Skip invalid files
        }
      }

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

      // Check access
      final hasAccess = await _apiService.checkAccess(productId);
      if (!hasAccess) {
        _errorMessage = 'You do not have access to this content';
        notifyListeners();
        return null;
      }

      // Get decryption key from server
      final keyData = await _apiService.getDecryptionKey(productId);
      final keyBase64 = keyData['drm_key'] as String;
      final decryptionKey = base64Decode(keyBase64);

      // Decrypt file
      final decryptedData = await ReaderDRMService.decryptFile(
        drmFile: drmFile,
        decryptionKey: Uint8List.fromList(decryptionKey),
        onProgress: onProgress,
      );

      // Log access
      final fileType = info['file_type'] as String;
      if (fileType == 'ebook') {
        await _apiService.logRead(productId);
      } else {
        await _apiService.logPlay(productId);
      }

      return decryptedData;
    } catch (e) {
      _errorMessage = 'Failed to decrypt file: $e';
      notifyListeners();
      return null;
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
