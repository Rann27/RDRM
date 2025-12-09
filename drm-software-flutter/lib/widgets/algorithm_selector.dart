import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/encryption_provider.dart';
import '../services/crypto_service.dart';

class AlgorithmSelectorWidget extends StatelessWidget {
  const AlgorithmSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EncryptionProvider>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Encryption Algorithm',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AlgorithmCard(
                title: 'AES-256',
                description: 'Advanced Encryption Standard',
                icon: Icons.security,
                isSelected:
                    provider.selectedAlgorithm == EncryptionAlgorithm.AES,
                onTap: provider.isEncrypting
                    ? null
                    : () => provider.setAlgorithm(EncryptionAlgorithm.AES),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _AlgorithmCard(
                title: 'Twofish',
                description: 'High-security cipher',
                icon: Icons.vpn_key,
                isSelected:
                    provider.selectedAlgorithm == EncryptionAlgorithm.Twofish,
                onTap: provider.isEncrypting
                    ? null
                    : () => provider.setAlgorithm(EncryptionAlgorithm.Twofish),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 20,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Both algorithms use 256-bit keys and RSA-2048 for key encryption',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AlgorithmCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onTap;

  const _AlgorithmCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
              : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? theme.colorScheme.primary : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
