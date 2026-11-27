import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/theme_controller.dart';
import '../../../services/ads/ad_providers.dart';
import '../../../services/documents/providers/document_providers.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../services/ocr/ocr_script.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../services/privacy/local_data_wipe_service.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/snap_text_logo.dart';

/// Settings — theme, OCR preference, privacy summary, and local data wipe.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  OcrScript _scriptForLanguage(String language) {
    switch (language) {
      case 'Hindi':
        return OcrScript.devanagari;
      case 'English':
        return OcrScript.latin;
      default:
        return OcrScript.auto;
    }
  }

  Future<void> _showPrivacySummary(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Privacy summary'),
          content: const SingleChildScrollView(
            child: Text(
              'SnapText is designed to work offline for scanning and OCR on your device.\n\n'
              '• Camera and gallery access are used only to capture or pick images you choose.\n'
              '• OCR runs on-device with Google ML Kit. Images and extracted text are not uploaded by SnapText for recognition.\n'
              '• Saved documents, page images, and preferences stay in app-private storage on this device.\n'
              '• Export creates local files you share through the system share sheet.\n'
              '• Optional Home-screen advertising uses Google AdMob. Document images and OCR text are never sent to AdMob.\n'
              '• Optional SnapText Pro uses Google Play Billing via RevenueCat. Document images and OCR text are never sent to RevenueCat.\n'
              '• Advertising and purchase validation may require network access and Google’s consent / privacy messaging where required by law.\n\n'
              'A hosted privacy-policy URL is still required before a Play Store listing. '
              'This in-app summary is not a published policy.',
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete local data?'),
          content: const Text(
            'This permanently deletes saved documents, page images, temporary '
            'selections, and export cache on this device. Theme preference is kept.\n\n'
            'This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete everything'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: AppSpacing.lg),
              Expanded(child: Text('Deleting local data…')),
            ],
          ),
        );
      },
    );

    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final wipe = LocalDataWipeService(
        database: ref.read(appDatabaseProvider),
        imageStorage: ref.read(imageStorageServiceProvider),
      );
      await wipe.wipeLocalData(prefs);
      await ref.read(imageSelectionProvider.notifier).clearSelection(
            deleteFiles: false,
          );
      ref.read(documentSaveProvider.notifier).reset();
      ref.read(ocrSessionProvider.notifier).reset();
      ref.invalidate(documentListProvider);
      ref.invalidate(appDatabaseProvider);
    } catch (_) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete all local data. Please try again.'),
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local SnapText data deleted.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeControllerProvider);
    final appLanguage = ref.watch(appLanguageProvider);
    final ocrLanguage = ref.watch(ocrLanguageProvider);
    final resolvedOcr = AppConstants.ocrLanguages.contains(ocrLanguage)
        ? ocrLanguage
        : AppConstants.ocrLanguages.first;
    final resolvedApp = AppConstants.appLanguages.contains(appLanguage)
        ? appLanguage
        : AppConstants.appLanguages.first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Settings', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Appearance, OCR preference, and local privacy controls.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionTitle(title: 'Appearance'),
            AppCard(
              padding: EdgeInsets.zero,
              child: RadioGroup<ThemeMode>(
                groupValue: themeMode,
                onChanged: (value) {
                  if (value != null) {
                    ref
                        .read(themeControllerProvider.notifier)
                        .setThemeMode(value);
                  }
                },
                child: const Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      title: Text('System'),
                      subtitle: Text('Follow device setting'),
                      value: ThemeMode.system,
                    ),
                    Divider(height: 1),
                    RadioListTile<ThemeMode>(
                      title: Text('Light'),
                      value: ThemeMode.light,
                    ),
                    Divider(height: 1),
                    RadioListTile<ThemeMode>(
                      title: Text('Dark'),
                      value: ThemeMode.dark,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionTitle(title: 'Recognition'),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: resolvedOcr,
                  decoration: const InputDecoration(
                    labelText: 'OCR script preference',
                    prefixIcon: Icon(Icons.translate_outlined),
                  ),
                  items: AppConstants.ocrLanguages
                      .map(
                        (lang) =>
                            DropdownMenuItem(value: lang, child: Text(lang)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    ref.read(ocrLanguageProvider.notifier).setLanguage(value);
                    ref
                        .read(ocrSessionProvider.notifier)
                        .setScript(_scriptForLanguage(value));
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Auto uses mixed Latin and Devanagari. English is Latin only. Hindi is Devanagari only.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md12),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: resolvedApp,
                  decoration: const InputDecoration(
                    labelText: 'App language',
                    prefixIcon: Icon(Icons.language_outlined),
                  ),
                  items: AppConstants.appLanguages
                      .map(
                        (lang) =>
                            DropdownMenuItem(value: lang, child: Text(lang)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(appLanguageProvider.notifier).setLanguage(value);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Display preference only. The interface stays in English for now.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionTitle(title: 'Storage and privacy'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy summary'),
              subtitle: const Text(
                'How SnapText handles data on this device',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPrivacySummary(context),
            ),
            const Divider(height: 1),
            const _AdvertisingPrivacyOptionsTile(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.error,
              ),
              title: Text(
                'Delete local data',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              subtitle: const Text(
                'Removes saved documents, images, and selections',
              ),
              onTap: () => _confirmWipe(context, ref),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionTitle(title: 'About'),
            Row(
              children: [
                const SnapTextLogo(size: 48),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        AppConstants.tagline,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Version ${AppConstants.version}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Clearance above bottom navigation.
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

/// Shown only when UMP reports privacy options are required.
class _AdvertisingPrivacyOptionsTile extends ConsumerWidget {
  const _AdvertisingPrivacyOptionsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requiredAsync = ref.watch(privacyOptionsRequiredProvider);
    return requiredAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (required) {
        if (!required) return const SizedBox.shrink();
        return Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.ads_click_outlined),
              title: const Text('Advertising privacy options'),
              subtitle: const Text(
                'Review or change advertising consent choices',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final error = await ref
                    .read(adConsentServiceProvider)
                    .showPrivacyOptionsForm();
                if (!context.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Could not open privacy options: ${error.message}',
                      ),
                    ),
                  );
                  return;
                }
                ref.invalidate(adBootstrapProvider);
                ref.invalidate(privacyOptionsRequiredProvider);
                ref.read(nativeAdServiceProvider).resetForReload();
              },
            ),
            const Divider(height: 1),
          ],
        );
      },
    );
  }
}