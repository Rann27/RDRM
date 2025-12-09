import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';

class EbookReaderScreen extends StatefulWidget {
  final File drmFile;
  final Map<String, dynamic> fileInfo;

  const EbookReaderScreen({
    super.key,
    required this.drmFile,
    required this.fileInfo,
  });

  @override
  State<EbookReaderScreen> createState() => _EbookReaderScreenState();
}

class _EbookReaderScreenState extends State<EbookReaderScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  File? _decryptedFile;
  int _currentPage = 0;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _decryptAndLoad();
  }

  Future<void> _decryptAndLoad() async {
    final libraryProvider = context.read<LibraryProvider>();

    try {
      // Decrypt file
      final decryptedData = await libraryProvider.decryptFile(
        widget.drmFile,
        (progress) {
          // Could show progress here
        },
      );

      if (decryptedData == null) {
        setState(() {
          _errorMessage = libraryProvider.errorMessage ?? 'Decryption failed';
          _isLoading = false;
        });
        return;
      }

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final extension = path.extension(widget.drmFile.path).contains('pdf')
          ? '.pdf'
          : '.epub';
      final tempFile = File(
        path.join(tempDir.path,
            'temp_${DateTime.now().millisecondsSinceEpoch}$extension'),
      );
      await tempFile.writeAsBytes(decryptedData);

      setState(() {
        _decryptedFile = tempFile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to open file: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // Clean up temp file
    _decryptedFile?.deleteSync();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          path.basenameWithoutExtension(widget.drmFile.path),
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: theme.colorScheme.primaryContainer,
        actions: [
          if (_totalPages > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Page ${_currentPage + 1} / $_totalPages',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Decrypting and loading...',
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  ),
                )
              : _decryptedFile != null && _decryptedFile!.path.endsWith('.pdf')
                  ? PDFView(
                      filePath: _decryptedFile!.path,
                      enableSwipe: true,
                      swipeHorizontal: false,
                      autoSpacing: true,
                      pageFling: true,
                      pageSnap: true,
                      onRender: (pages) {
                        setState(() {
                          _totalPages = pages ?? 0;
                        });
                      },
                      onPageChanged: (page, total) {
                        setState(() {
                          _currentPage = page ?? 0;
                        });
                      },
                      onError: (error) {
                        setState(() {
                          _errorMessage = error.toString();
                        });
                      },
                    )
                  : Center(
                      child: Text(
                        'EPUB viewer not fully implemented.\nFile decrypted successfully!',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
    );
  }
}
