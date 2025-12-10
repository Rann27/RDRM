import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/library_provider.dart';

class VideoPlayerScreen extends StatefulWidget {
  final File drmFile;
  final Map<String, dynamic> fileInfo;

  const VideoPlayerScreen({
    super.key,
    required this.drmFile,
    required this.fileInfo,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  File? _tempFile;

  @override
  void initState() {
    super.initState();
    _decryptAndLoad();
  }

  Future<void> _decryptAndLoad() async {
    final libraryProvider = context.read<LibraryProvider>();

    try {
      print('🎬 Attempting to decrypt video file...');

      // Decrypt file
      final decryptedData = await libraryProvider.decryptFile(
        widget.drmFile,
        (progress) {
          print(
              '📊 Decryption progress: ${(progress * 100).toStringAsFixed(1)}%');
        },
      );

      if (decryptedData == null) {
        setState(() {
          _errorMessage = libraryProvider.errorMessage ?? 'Decryption failed';
          _isLoading = false;
        });
        return;
      }

      print(
          '✅ Video decrypted successfully! Size: ${decryptedData.length} bytes');

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      _tempFile = File(
        path.join(
          tempDir.path,
          'decrypted_${path.basenameWithoutExtension(widget.drmFile.path)}.mp4',
        ),
      );
      await _tempFile!.writeAsBytes(decryptedData);

      print('💾 Temp file saved: ${_tempFile!.path}');

      setState(() {
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Error decrypting video: $e');
      print('Stack trace: $stackTrace');
      setState(() {
        _errorMessage = 'Failed to decrypt video: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _openInPlayer() async {
    if (_tempFile == null) return;

    final uri = Uri.file(_tempFile!.path);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open video player')),
        );
      }
    }
  }

  @override
  void dispose() {
    // Don't delete file immediately so external player can use it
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
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Decrypting and loading video...',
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
              : _tempFile != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 80,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Video Decrypted Successfully!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'File: ${path.basename(_tempFile!.path)}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Size: ${(_tempFile!.lengthSync() / 1024 / 1024).toStringAsFixed(2)} MB',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: _openInPlayer,
                            icon: const Icon(Icons.play_circle),
                            label: const Text('Open in Default Video Player'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              textStyle: const TextStyle(fontSize: 16),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Go Back'),
                          ),
                        ],
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
    );
  }
}
