import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../library/presentation/library_provider.dart';
import '../domain/app_settings.dart';
import 'settings_provider.dart';
import 'widgets/settings_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSettings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: asyncSettings.when(
        loading: () => const LoadingView(),
        error: (err, _) => ErrorView(
          onRetry: () => ref.invalidate(settingsProvider),
        ),
        data: (s) => _SettingsBody(settings: s),
      ),
    );
  }
}

class _SettingsBody extends ConsumerWidget {
  const _SettingsBody({required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(settingsProvider.notifier);
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(LL.s3),
      children: [
        SettingsSectionCard(
          title: AppStrings.settingsAppearance,
          children: [
            Text(AppStrings.settingsThemeMode, style: theme.textTheme.bodyMedium),
            const SizedBox(height: LL.s1),
            SegmentedButton<AppThemePreference>(
              segments: const [
                ButtonSegment(
                  value: AppThemePreference.system,
                  label: Text(AppStrings.settingsThemeSystem),
                ),
                ButtonSegment(
                  value: AppThemePreference.light,
                  label: Text(AppStrings.settingsThemeLight),
                ),
                ButtonSegment(
                  value: AppThemePreference.dark,
                  label: Text(AppStrings.settingsThemeDark),
                ),
              ],
              selected: {settings.themePreference},
              onSelectionChanged: (sel) => notifier.updateSettings(
                (c) => c.copyWith(themePreference: sel.first),
              ),
            ),
            const SizedBox(height: LL.s3),
            Text(AppStrings.settingsAccentColor, style: theme.textTheme.bodyMedium),
            const SizedBox(height: LL.s1),
            AccentSwatchPicker(
              selectedId: settings.accentId,
              onSelected: (id) =>
                  notifier.updateSettings((c) => c.copyWith(accentId: id)),
            ),
          ],
        ),
        const SizedBox(height: LL.s3),
        SettingsSectionCard(
          title: AppStrings.settingsTypography,
          children: [
            Text(AppStrings.settingsPreviewLabel, style: theme.textTheme.labelSmall),
            const SizedBox(height: LL.s1),
            Container(
              padding: const EdgeInsets.all(LL.s2),
              decoration: BoxDecoration(
                color: t.activeLine,
                border: Border(left: BorderSide(color: t.accent, width: 4)),
                borderRadius: BorderRadius.circular(LL.rCardSm),
              ),
              child: Text(
                AppStrings.settingsPreviewSample,
                style: readerTextStyle(
                  context,
                  size: settings.fontSize,
                  lineHeight: settings.lineSpacing,
                  dyslexiaFont: settings.dyslexiaFont,
                ),
              ),
            ),
            const SizedBox(height: LL.s2),
            _LabeledSlider(
              label: AppStrings.settingsFontSize,
              valueLabel: '${settings.fontSize.round()} sp',
              value: settings.fontSize,
              min: 16,
              max: 32,
              divisions: 16,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(fontSize: v)),
            ),
            _LabeledSlider(
              label: AppStrings.settingsLineSpacing,
              valueLabel: settings.lineSpacing.toStringAsFixed(1),
              value: settings.lineSpacing,
              min: 1.2,
              max: 2.2,
              divisions: 10,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(lineSpacing: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.settingsDyslexiaFont),
              subtitle: const Text(AppStrings.settingsDyslexiaSubtitle),
              value: settings.dyslexiaFont,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(dyslexiaFont: v)),
            ),
          ],
        ),
        const SizedBox(height: LL.s3),
        SettingsSectionCard(
          title: AppStrings.settingsAudioSection,
          children: [
            Text(AppStrings.settingsDefaultLang, style: theme.textTheme.bodyMedium),
            const SizedBox(height: LL.s1),
            Wrap(
              spacing: LL.s1,
              runSpacing: LL.s1,
              children: [
                _langChip(DefaultPageLanguage.auto, AppStrings.settingsLangAuto, notifier),
                _langChip(DefaultPageLanguage.en, AppStrings.settingsLangEn, notifier),
                _langChip(DefaultPageLanguage.hi, AppStrings.settingsLangHi, notifier),
                _langChip(DefaultPageLanguage.gu, AppStrings.settingsLangGu, notifier),
              ],
            ),
            const SizedBox(height: LL.s2),
            _LabeledSlider(
              label: AppStrings.settingsSpeechSpeed,
              valueLabel: '${settings.ttsSpeed.toStringAsFixed(1)}x',
              value: settings.ttsSpeed,
              min: 0.5,
              max: 1.5,
              divisions: 10,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(ttsSpeed: v)),
            ),
            _LabeledSlider(
              label: AppStrings.settingsSpeechPitch,
              valueLabel: '${settings.ttsPitch.toStringAsFixed(1)}x',
              value: settings.ttsPitch,
              min: 0.5,
              max: 1.5,
              divisions: 10,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(ttsPitch: v)),
            ),
            _LabeledSlider(
              label: AppStrings.settingsDictationGap,
              valueLabel: '${settings.gapSeconds} s',
              value: settings.gapSeconds.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(gapSeconds: v.round())),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.settingsAutoAdvance),
              value: settings.autoAdvance,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(autoAdvance: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(AppStrings.settingsFocusMode),
              subtitle: const Text(AppStrings.settingsFocusSubtitle),
              value: settings.focusMode,
              onChanged: (v) =>
                  notifier.updateSettings((c) => c.copyWith(focusMode: v)),
            ),
          ],
        ),
        const SizedBox(height: LL.s3),
        SettingsSectionCard(
          title: AppStrings.settingsOfflineData,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Symbols.download_for_offline, color: t.accentText),
              title: const Text(AppStrings.settingsManagePacks),
              subtitle: const Text(AppStrings.settingsManagePacksSubtitle),
              trailing: const Icon(Symbols.chevron_right),
              onTap: () => context.push('/settings/packs'),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Symbols.delete_forever, color: theme.colorScheme.error),
              title: Text(
                AppStrings.settingsClearData,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              subtitle: const Text(AppStrings.settingsClearDataSubtitle),
              onTap: () => _confirmClear(context, ref, notifier),
            ),
          ],
        ),
      ],
    );
  }

  Widget _langChip(
    DefaultPageLanguage lang,
    String label,
    SettingsNotifier notifier,
  ) {
    return ChoiceChip(
      label: Text(label),
      selected: settings.defaultLang == lang,
      onSelected: (_) =>
          notifier.updateSettings((c) => c.copyWith(defaultLang: lang)),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    WidgetRef ref,
    SettingsNotifier notifier,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.settingsClearConfirmTitle),
        content: const Text(AppStrings.settingsClearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.settingsClearConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(libraryProvider.notifier).clearAll();
      await notifier.resetAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.settingsClearedNotice)),
        );
      }
    }
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text(
              valueLabel,
              style: theme.textTheme.labelLarge?.copyWith(color: t.accentText),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
