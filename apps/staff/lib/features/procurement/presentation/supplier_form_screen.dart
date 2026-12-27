import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';

/// The create and edit form of S5.1.
///
/// The validators are the contract's own shapes, so the form stops a request
/// the server already names invalid and never decides what the server accepts.
class SupplierFormScreen extends ConsumerWidget {
  const SupplierFormScreen({super.key, this.supplierId});

  /// Null on the create route, the supplier to edit otherwise.
  final String? supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = supplierId;
    if (id == null) return const _Form(supplier: null);

    final AsyncValue<Supplier> supplier = ref.watch(supplierProvider(id));
    return switch (supplier) {
      AsyncData<Supplier>(:final value) => _Form(supplier: value),
      AsyncError<Supplier>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.suppliers_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<Supplier>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<Supplier>()
                : BkdAsyncFailure<Supplier>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(supplierProvider(id)),
                  ),
            builder: (context, value) => _Form(supplier: value),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.suppliers_edit)),
        body: const BkdSkeletonList(itemCount: 6),
      ),
    };
  }
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

final class _Form extends ConsumerStatefulWidget {
  const _Form({required this.supplier});

  final Supplier? supplier;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _code = TextEditingController(text: widget.supplier?.code);
  late final TextEditingController _name = TextEditingController(text: widget.supplier?.name);
  late final TextEditingController _contact = TextEditingController(
    text: widget.supplier?.contactName,
  );
  late final TextEditingController _phone = TextEditingController(text: widget.supplier?.phone);
  late final TextEditingController _email = TextEditingController(text: widget.supplier?.email);
  late final TextEditingController _address = TextEditingController(text: widget.supplier?.address);
  late final TextEditingController _taxNumber = TextEditingController(
    text: widget.supplier?.taxNumber,
  );
  late String? _currency = _normalizeCurrency(widget.supplier?.defaultCurrency);
  late final TextEditingController _terms = TextEditingController(
    text: widget.supplier?.paymentTermsDays?.toString(),
  );
  late final TextEditingController _notes = TextEditingController(text: widget.supplier?.notes);

  bool get _isEdit => widget.supplier != null;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _code,
      _name,
      _contact,
      _phone,
      _email,
      _address,
      _taxNumber,
      _terms,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.procurementWrite) ?? false;
    final List<String> configured = salesCurrencies(ref);
    final String? savedCurrency = _currency;
    final List<String> currencies = <String>[
      ...configured,
      // Keep a legacy code the deployment no longer configures selectable so
      // editing another field does not silently drop it.
      if (savedCurrency != null && !configured.contains(savedCurrency)) savedCurrency,
    ];
    final String selectedCurrency = savedCurrency ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.suppliers_edit : l10n.suppliers_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('supplier_code'),
                          controller: _code,
                          label: l10n.suppliers_code,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: (value) => _validateCode(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('supplier_name'),
                          controller: _name,
                          label: l10n.suppliers_name,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(160),
                          ],
                          validator: (value) => _required(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _contact,
                          label: l10n.suppliers_contact,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _phone,
                          label: l10n.suppliers_phone,
                          keyboardType: TextInputType.phone,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: (value) => _validatePhone(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _email,
                          label: l10n.suppliers_email,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          validator: (value) => _validateEmail(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _address,
                          label: l10n.suppliers_address,
                          maxLines: 2,
                          minLines: 1,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(4000),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _taxNumber,
                          label: l10n.suppliers_taxNumber,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(40),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        DropdownButtonFormField<String>(
                          key: const Key('supplier_default_currency'),
                          initialValue: selectedCurrency,
                          isExpanded: true,
                          decoration: InputDecoration(labelText: l10n.suppliers_defaultCurrency),
                          items: <DropdownMenuItem<String>>[
                            DropdownMenuItem<String>(
                              value: '',
                              child: Text(l10n.suppliers_defaultCurrencyNone),
                            ),
                            for (final currency in currencies)
                              DropdownMenuItem<String>(value: currency, child: Text(currency)),
                          ],
                          onChanged: (value) =>
                              setState(() => _currency = _normalizeCurrency(value)),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _terms,
                          label: l10n.suppliers_paymentTerms,
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: (value) => _validateTerms(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _notes,
                          label: l10n.suppliers_notes,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(4000),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('supplier_save'),
                    label: l10n.suppliers_save,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The write the form currently holds; an empty field is absent.
  SupplierWrite _write() => SupplierWrite(
    code: _code.text.trim(),
    name: _name.text.trim(),
    contactName: _optional(_contact),
    phone: _optional(_phone),
    email: _optional(_email),
    address: _optional(_address),
    taxNumber: _optional(_taxNumber),
    defaultCurrency: _currency,
    paymentTermsDays: int.tryParse(_terms.text.trim()),
    notes: _optional(_notes),
  );

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  /// The contract stores a three-letter uppercase code; a legacy lowercase
  /// value is normalised on load and an empty value means no default currency.
  static String? _normalizeCurrency(String? value) {
    final String currency = value?.trim().toUpperCase() ?? '';
    return currency.isEmpty ? null : currency;
  }

  Future<void> _save(String idempotencyKey) async {
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final l10n = AppLocalizations.of(context);
    final SupplierWrites writes = ref.read(supplierWritesProvider);
    try {
      final Supplier saved = _isEdit
          ? await writes.update(
              widget.supplier!.supplierId,
              _write(),
              idempotencyKey: idempotencyKey,
            )
          : await writes.create(_write(), idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, _isEdit ? l10n.suppliers_updated : l10n.suppliers_created);
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.supplier(saved.supplierId));
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        failure is AppFailure
            ? ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false)
            : l10n.error_unexpected,
      );
      rethrow;
    }
  }

  String? _required(AppLocalizations l10n, String? value) =>
      (value == null || value.trim().isEmpty) ? l10n.suppliers_fieldRequired : null;

  String? _validateCode(AppLocalizations l10n, String? value) {
    final String code = value?.trim() ?? '';
    if (code.isEmpty) return l10n.suppliers_fieldRequired;
    if (!SupplierWrite.codePattern.hasMatch(code)) return l10n.suppliers_fieldCode;
    return null;
  }

  String? _validatePhone(AppLocalizations l10n, String? value) {
    final String phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (phone.replaceAll(RegExp(r'\D'), '').length < 6) return l10n.suppliers_fieldPhone;
    return null;
  }

  String? _validateEmail(AppLocalizations l10n, String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    return SupplierWrite.emailPattern.hasMatch(email) ? null : l10n.suppliers_fieldEmail;
  }

  String? _validateTerms(AppLocalizations l10n, String? value) {
    final String terms = value?.trim() ?? '';
    if (terms.isEmpty) return null;
    final int? days = int.tryParse(terms);
    if (days == null || days < 0 || days > 365) return l10n.suppliers_fieldTerms;
    return null;
  }
}
