import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../services/crypto_service.dart';
import '../services/drm_service.dart';

class EncryptionProvider with ChangeNotifier {
  File? _selectedFile;
  EncryptionAlgorithm _selectedAlgorithm = EncryptionAlgorithm.AES;
  bool _isEncrypting = false;
  double _progress = 0.0;
  String? _errorMessage;
  File? _outputFile;
  List<Map<String, dynamic>> _encryptedFiles = [];

  File? get selectedFile => _selectedFile;
  EncryptionAlgorithm get selectedAlgorithm => _selectedAlgorithm;
  bool get isEncrypting => _isEncrypting;
  double get progress => _progress;
  String? get errorMessage => _errorMessage;
  File? get outputFile => _outputFile;
  List<Map<String, dynamic>> get encryptedFiles => _encryptedFiles;

  void setAlgorithm(EncryptionAlgorithm algorithm) {
    _selectedAlgorithm = algorithm;
    notifyListeners();
  }

  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub', 'pdf', 'mp4', 'mkv', 'avi', 'mov'],
      );

      if (result != null && result.files.single.path != null) {
        _selectedFile = File(result.files.single.path!);
        _errorMessage = null;
        _outputFile = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Error picking file: $e';
      notifyListeners();
    }
  }

  Future<void> encryptFile({
    required String title,
    required String description,
    String version = '1.0',
  }) async {
    if (_selectedFile == null) {
      _errorMessage = 'Please select a file first';
      notifyListeners();
      return;
    }

    _isEncrypting = true;
    _progress = 0.0;
    _errorMessage = null;
    _outputFile = null;
    notifyListeners();

    try {
      // Get output directory
      final directory = await getApplicationDocumentsDirectory();
      final outputPath = directory.path;

      // Encrypt file and upload to server
      final result = await DRMService.encryptFile(
        inputFile: _selectedFile!,
        outputPath: outputPath,
        title: title,
        description: description,
        algorithm: _selectedAlgorithm,
        version: version,
        onProgress: (progress) {
          _progress = progress;
          notifyListeners();
        },
      );

      if (result['success']) {
        _outputFile = result['file'];

        // Get file info
        final fileInfo = await DRMService.getDRMFileInfo(_outputFile!);
        fileInfo['product_id'] = result['product_id'];
        fileInfo['title'] = title;

        _encryptedFiles.add({
          'file': _outputFile!,
          'info': fileInfo,
          'created': DateTime.now(),
        });

        _isEncrypting = false;
        notifyListeners();
      } else {
        throw Exception(
            result['message'] ?? 'Failed to encrypt and store product');
      }
    } catch (e) {
      _errorMessage = 'Encryption failed: $e';
      _isEncrypting = false;
      notifyListeners();
    }
  }

  void clearSelection() {
    _selectedFile = null;
    _outputFile = null;
    _errorMessage = null;
    _progress = 0.0;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
