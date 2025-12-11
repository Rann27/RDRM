import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:epub_view/epub_view.dart';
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
  EpubController? _epubController;
  final PdfViewerController _pdfController = PdfViewerController();
  double _epubFontSize = 16.0; // For EPUB zoom
  double _pdfZoomLevel = 0.5; // Start at smaller zoom for PDF
  double _customScale =
      1.0; // Additional scale for PDF to bypass Syncfusion limits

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

      // Determine file type from magic bytes
      String extension = '.epub'; // Default

      print('📦 Decrypted data length: ${decryptedData.length}');
      if (decryptedData.isNotEmpty) {
        print('📦 First 4 bytes: ${decryptedData.sublist(0, 4)}');
        // Check for ZIP/EPUB magic bytes: PK.. (0x50, 0x4B, 0x03, 0x04)
        if (decryptedData[0] == 0x50 && decryptedData[1] == 0x4B) {
          print('✅ Detected ZIP/EPUB header');
        } else if (decryptedData.length > 4 &&
            decryptedData[0] == 0x25 &&
            decryptedData[1] == 0x50 &&
            decryptedData[2] == 0x44 &&
            decryptedData[3] == 0x46) {
          print('✅ Detected PDF header');
          extension = '.pdf';
        } else {
          print('⚠️ Unknown file header - Decryption might be corrupted');
        }
      }

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        path.join(tempDir.path,
            'temp_${DateTime.now().millisecondsSinceEpoch}$extension'),
      );
      await tempFile.writeAsBytes(decryptedData);

      // Initialize EPUB controller if needed
      if (extension == '.epub') {
        print('📖 Initializing EPUB controller with openData...');

        try {
          _epubController = EpubController(
            document: EpubDocument.openData(decryptedData),
          );
        } catch (e) {
          print('❌ Error initializing EPUB controller: $e');
          if (e.toString().contains('RangeError')) {
            throw Exception(
                'EPUB Parsing Error: The viewer cannot parse the navigation structure of this specific EPUB file. Please try a different EPUB file.');
          }
          rethrow;
        }
      }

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
    _epubController?.dispose();
    _pdfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPdf =
        _decryptedFile != null && _decryptedFile!.path.endsWith('.pdf');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          path.basenameWithoutExtension(widget.drmFile.path),
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: theme.colorScheme.primaryContainer,
        actions: [
          if (_totalPages > 0 && isPdf)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Page ${_currentPage + 1} / $_totalPages',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          // Zoom controls
          if (!_isLoading && _errorMessage == null) ...[
            IconButton(
              icon: const Icon(Icons.zoom_out),
              onPressed: _zoomOut,
              tooltip: 'Zoom Out',
            ),
            IconButton(
              icon: const Icon(Icons.zoom_in),
              onPressed: _zoomIn,
              tooltip: 'Zoom In',
            ),
            if (isPdf)
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _resetZoom,
                tooltip: 'Reset Zoom',
              ),
          ],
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
                  : Listener(
                      onPointerSignal: (event) {
                        if (event is PointerScrollEvent) {
                          // Check if Ctrl is pressed
                          if (HardwareKeyboard.instance.isControlPressed) {
                            if (event.scrollDelta.dy < 0) {
                              // Scroll up = Zoom in
                              _zoomIn();
                            } else if (event.scrollDelta.dy > 0) {
                              // Scroll down = Zoom out
                              _zoomOut();
                            }
                          }
                        }
                      },
                      child: _decryptedFile != null &&
                              _decryptedFile!.path.endsWith('.pdf')
                          ? Center(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width *
                                    _customScale,
                                child: SfPdfViewer.memory(
                                  _decryptedFile!.readAsBytesSync(),
                                  controller: _pdfController,
                                  initialZoomLevel: 1.0,
                                  maxZoomLevel: 10.0,
                                  enableDoubleTapZooming: false,
                                  canShowScrollHead: false,
                                  pageLayoutMode: PdfPageLayoutMode.continuous,
                                  onDocumentLoaded:
                                      (PdfDocumentLoadedDetails details) {
                                    setState(() {
                                      _totalPages =
                                          details.document.pages.count;
                                    });
                                  },
                                  onPageChanged:
                                      (PdfPageChangedDetails details) {
                                    setState(() {
                                      _currentPage = details.newPageNumber - 1;
                                    });
                                  },
                                  onDocumentLoadFailed:
                                      (PdfDocumentLoadFailedDetails details) {
                                    print('PDF Load Failed: ${details.error}');
                                    print(
                                        'Description: ${details.description}');
                                    setState(() {
                                      _errorMessage =
                                          '${details.error}\n${details.description}';
                                    });
                                  },
                                ),
                              ),
                            )
                          : _epubController != null
                              ? EpubView(
                                  controller: _epubController!,
                                  builders:
                                      EpubViewBuilders<DefaultBuilderOptions>(
                                    options: DefaultBuilderOptions(
                                      textStyle: TextStyle(
                                        fontSize: _epubFontSize,
                                        height: 1.5,
                                      ),
                                    ),
                                    chapterDividerBuilder: (_) =>
                                        const Divider(),
                                    errorBuilder: (_, error) => Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.error_outline,
                                              size: 48,
                                              color: theme.colorScheme.error,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'EPUB Error: $error',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: theme.colorScheme.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  onDocumentLoaded: (document) {
                                    print(
                                        '📖 EPUB Document loaded successfully');
                                  },
                                  onChapterChanged: (value) {
                                    print(
                                        '📖 Chapter changed: ${value?.chapterNumber}');
                                  },
                                )
                              : Center(
                                  child: Text(
                                    'Failed to initialize EPUB viewer.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ),
                    ),
    );
  }

  void _zoomIn() {
    setState(() {
      if (_decryptedFile != null && _decryptedFile!.path.endsWith('.pdf')) {
        if (_customScale < 1.0) {
          _customScale = (_customScale + 0.1).clamp(0.1, 1.0);
        } else {
          double newZoom = _pdfController.zoomLevel + 0.1;
          if (newZoom <= 10.0) {
            _pdfController.zoomLevel = newZoom;
          }
        }
      } else {
        // EPUB font size increase
        _epubFontSize = (_epubFontSize + 2).clamp(12.0, 32.0);
        _refreshEpubView();
      }
    });
  }

  void _zoomOut() {
    setState(() {
      if (_decryptedFile != null && _decryptedFile!.path.endsWith('.pdf')) {
        if (_pdfController.zoomLevel > 1.0) {
          double newZoom = _pdfController.zoomLevel - 0.1;
          if (newZoom < 1.0) newZoom = 1.0;
          _pdfController.zoomLevel = newZoom;
        } else {
          _customScale = (_customScale - 0.1).clamp(0.1, 1.0);
        }
      } else {
        // EPUB font size decrease
        _epubFontSize = (_epubFontSize - 2).clamp(12.0, 32.0);
        // Recreate EPUB controller with new font size
        _refreshEpubView();
      }
    });
  }

  void _resetZoom() {
    setState(() {
      if (_decryptedFile != null && _decryptedFile!.path.endsWith('.pdf')) {
        _pdfController.zoomLevel = 1.0;
        _customScale = 1.0;
      } else {
        _epubFontSize = 16.0;
        _refreshEpubView();
      }
    });
  }

  void _refreshEpubView() {
    // Force rebuild of EPUB view with new font size
    // The EpubView will automatically re-render with updated DefaultBuilderOptions
    setState(() {});
  }
}
