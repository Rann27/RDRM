import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/encryption_provider.dart';
import '../widgets/file_selector.dart';
import '../widgets/algorithm_selector.dart';
import '../widgets/encryption_button.dart';
import '../widgets/result_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _versionController = TextEditingController(text: '1.0');

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _versionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EncryptionProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer.withOpacity(0.3),
              theme.colorScheme.secondaryContainer.withOpacity(0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                _buildHeader(theme).animate().fadeIn().slideY(
                      begin: -0.3,
                      duration: 600.ms,
                      curve: Curves.easeOut,
                    ),
                const SizedBox(height: 32),

                // Main Card
                Card(
                  elevation: 8,
                  shadowColor: theme.colorScheme.primary.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // File Selector
                        const FileSelectorWidget(),
                        const SizedBox(height: 24),

                        // Algorithm Selector
                        const AlgorithmSelectorWidget(),
                        const SizedBox(height: 24),

                        // Product Metadata Inputs
                        _buildMetadataInputs(theme),
                        const SizedBox(height: 32),

                        // Encrypt Button
                        EncryptionButton(
                          onPressed: provider.selectedFile != null &&
                                  !provider.isEncrypting &&
                                  _titleController.text.isNotEmpty
                              ? () {
                                  provider.encryptFile(
                                    title: _titleController.text,
                                    description: _descriptionController.text,
                                    version: _versionController.text,
                                  );
                                }
                              : null,
                        ),

                        // Progress Indicator
                        if (provider.isEncrypting) ...[
                          const SizedBox(height: 24),
                          _buildProgressIndicator(provider, theme),
                        ],

                        // Error Message
                        if (provider.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _buildErrorMessage(provider, theme),
                        ],
                      ],
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(
                    begin: 0.2, duration: 600.ms, curve: Curves.easeOut),

                // Result Card
                if (provider.outputFile != null) ...[
                  const SizedBox(height: 24),
                  const ResultCard().animate().fadeIn(delay: 400.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        duration: 400.ms,
                        curve: Curves.easeOut,
                      ),
                ],

                // Recent Files
                if (provider.encryptedFiles.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  _buildRecentFiles(provider, theme).animate().fadeIn(
                        delay: 600.ms,
                      ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Icon(
          Icons.shield_outlined,
          size: 64,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'DRM Encryption Software',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Encrypt your ebooks and videos with military-grade security',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMetadataInputs(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Information',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Title
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: 'Title *',
            hintText: 'e.g., My Ebook - Chapter 1',
            prefixIcon: const Icon(Icons.title),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
        ),
        const SizedBox(height: 16),

        // Description
        TextField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Description',
            hintText: 'Product description...',
            prefixIcon: const Icon(Icons.description),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
        ),
        const SizedBox(height: 16),

        // Version
        TextField(
          controller: _versionController,
          decoration: InputDecoration(
            labelText: 'Version',
            hintText: '1.0',
            prefixIcon: const Icon(Icons.numbers),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(
    EncryptionProvider provider,
    ThemeData theme,
  ) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: provider.progress,
          borderRadius: BorderRadius.circular(8),
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        Text(
          '${(provider.progress * 100).toStringAsFixed(0)}% - Encrypting...',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(EncryptionProvider provider, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              provider.errorMessage!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            color: theme.colorScheme.error,
            onPressed: provider.clearError,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFiles(EncryptionProvider provider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Encrypted Files',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.encryptedFiles.length,
          itemBuilder: (context, index) {
            final item = provider
                .encryptedFiles[provider.encryptedFiles.length - 1 - index];
            final info = item['info'] as Map<String, dynamic>;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    info['file_type'] == 'ebook'
                        ? Icons.menu_book
                        : Icons.video_library,
                    color: theme.colorScheme.primary,
                  ),
                ),
                title: Text(
                  (item['file'] as File).path.split('/').last,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${info['algorithm']} • Product ID: ${info['product_id']}',
                ),
                trailing: Text(
                  '${(info['file_size'] / 1024 / 1024).toStringAsFixed(2)} MB',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
