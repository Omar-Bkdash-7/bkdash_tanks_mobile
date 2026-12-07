import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/preferences_controller.dart';
import '../domain/app_preferences.dart';

/// The first-run language and numeral chooser (C1.1).
///
/// The choices are local until Continue: applying a language is what marks the
/// chooser done, so tapping a card must not persist it or the router would
/// leave this screen before the numerals are chosen. Continue writes the pair
/// once; the router's refresh listener then sends the signed-out launch on to
/// Welcome with the deep link's `from` intact.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  late AppLanguage _language;
  late NumeralSystem _numerals;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final AppPreferences preferences = ref.read(preferencesProvider);
    _language = preferences.language;
    _numerals = preferences.numerals;
  }

  Future<void> _continue() async {
    setState(() => _saving = true);
    await ref.read(preferencesProvider.notifier).save(language: _language, numerals: _numerals);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(BkdSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: BkdSpacing.xl),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BkdBrandMark(size: 44),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  Text(l10n.language_title, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: BkdSpacing.sm),
                  Text(
                    l10n.language_body,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  _LanguageCard(
                    label: l10n.language_name_ar,
                    selected: _language == AppLanguage.ar,
                    onTap: () => setState(() => _language = AppLanguage.ar),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  _LanguageCard(
                    label: l10n.language_name_en,
                    selected: _language == AppLanguage.en,
                    onTap: () => setState(() => _language = AppLanguage.en),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  Text(l10n.language_numerals, style: theme.textTheme.titleSmall),
                  const SizedBox(height: BkdSpacing.xs),
                  BkdSegmentedSwitch<NumeralSystem>(
                    segments: <BkdSegment<NumeralSystem>>[
                      BkdSegment<NumeralSystem>(
                        value: NumeralSystem.western,
                        label: l10n.language_numerals_western,
                      ),
                      BkdSegment<NumeralSystem>(
                        value: NumeralSystem.easternArabic,
                        label: l10n.language_numerals_eastern,
                      ),
                    ],
                    selected: _numerals,
                    onChanged: (value) => setState(() => _numerals = value),
                  ),
                  const SizedBox(height: BkdSpacing.xl),
                  BkdButton(
                    label: l10n.language_continue,
                    expand: true,
                    loading: _saving,
                    onPressed: _continue,
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One language, named in its own script so a reader can find it without
/// understanding the current UI language.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BkdCard(
      onTap: onTap,
      semanticLabel: label,
      child: Row(
        children: <Widget>[
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: BkdSpacing.sm),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium)),
        ],
      ),
    );
  }
}
