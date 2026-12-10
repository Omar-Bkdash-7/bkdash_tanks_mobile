import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/price_lists_controller.dart';
import '../data/price_lists_repository.dart';
import '../domain/price_list.dart';

/// Creates a price list, or renames and toggles one (S2.3).
///
/// Returns the new or edited id, or null when the sheet was closed without a
/// save. The code is fixed after the create: the contract allows a change, but a
/// list's code is what documents and customers quote.
Future<String?> showPriceListFormSheet(BuildContext context, WidgetRef ref, {PriceList? existing}) {
  return showBkdBottomSheet<String>(
    context: context,
    builder: (context) => _PriceListFormSheet(existing: existing),
  );
}

final class _PriceListFormSheet extends ConsumerStatefulWidget {
  const _PriceListFormSheet({required this.existing});

  final PriceList? existing;

  @override
  ConsumerState<_PriceListFormSheet> createState() => _PriceListFormSheetState();
}

class _PriceListFormSheetState extends ConsumerState<_PriceListFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final RandomKeyGenerator _keys = RandomKeyGenerator();

  late final TextEditingController _code = TextEditingController(text: widget.existing?.code);
  late final TextEditingController _name = TextEditingController(text: widget.existing?.name);
  late bool _isDefault = widget.existing?.isDefault ?? false;
  late bool _isActive = widget.existing?.isActive ?? true;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              _isEdit ? l10n.priceLists_editList : l10n.priceLists_new,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdTextField(
              key: const Key('price_list_code'),
              controller: _code,
              label: l10n.priceLists_code,
              enabled: !_isEdit,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(20)],
              validator: (value) {
                final String code = value?.trim() ?? '';
                if (code.isEmpty) return l10n.priceLists_fieldRequired;
                return RegExp(r'^[A-Za-z0-9._-]{1,20}$').hasMatch(code)
                    ? null
                    : l10n.priceLists_fieldCode;
              },
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('price_list_name'),
              controller: _name,
              label: l10n.priceLists_name,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? l10n.priceLists_fieldRequired : null,
            ),
            const SizedBox(height: BkdSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              title: Text(l10n.priceLists_default),
              onChanged: (value) => setState(() => _isDefault = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isActive,
              title: Text(l10n.priceLists_active),
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('price_list_save'),
              label: l10n.priceLists_save,
              icon: Icons.check,
              expand: true,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final PriceListsSource source = ref.read(priceListsRepositoryProvider);
      final PriceList existing = widget.existing == null
          ? await source
                .create(
                  code: _code.text.trim(),
                  name: _name.text.trim(),
                  isDefault: _isDefault,
                  isActive: _isActive,
                  idempotencyKey: _keys.newKey(),
                )
                .then((PriceListDetail detail) => detail.list)
          : await source
                .update(
                  widget.existing!.priceListId,
                  name: _name.text.trim(),
                  isDefault: _isDefault,
                  isActive: _isActive,
                  idempotencyKey: _keys.newKey(),
                )
                .then((PriceListDetail detail) => detail.list);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.priceLists_saved);
      Navigator.of(context).pop(existing.priceListId);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      BkdSnackBars.error(
        context,
        error is AppFailure && error.message != null ? error.message! : l10n.error_unexpected,
      );
    }
  }
}
