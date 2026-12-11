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
import '../application/customer_writes.dart';
import '../application/customers_controller.dart';
import '../domain/customer.dart';
import 'customer_labels.dart';

/// The create and edit form of S2.2 (design/03: "forms with contract
/// validation").
///
/// The validators are the contract's own shapes: a code the gateway would take,
/// a two-decimal credit limit, terms inside 0..365. The screen never decides
/// what the server accepts; it only stops a request the contract already names
/// invalid.
class CustomerFormScreen extends ConsumerWidget {
  const CustomerFormScreen({super.key, this.customerId});

  /// Null on the create route, the customer to edit otherwise.
  final String? customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = customerId;
    if (id == null) return const _Form(customer: null);

    final AsyncValue<Customer> customer = ref.watch(customerProvider(id));
    return switch (customer) {
      AsyncData<Customer>(:final value) => _Form(customer: value),
      AsyncError<Customer>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.customers_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<Customer>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<Customer>()
                : BkdAsyncFailure<Customer>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(customerProvider(id)),
                  ),
            builder: (context, value) => _Form(customer: value),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.customers_edit)),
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
  const _Form({required this.customer});

  final Customer? customer;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _code = TextEditingController(text: widget.customer?.code);
  late final TextEditingController _name = TextEditingController(text: widget.customer?.name);
  late final TextEditingController _contact = TextEditingController(
    text: widget.customer?.contactName,
  );
  late final TextEditingController _phone = TextEditingController(text: widget.customer?.phone);
  late final TextEditingController _email = TextEditingController(text: widget.customer?.email);
  late final TextEditingController _city = TextEditingController(text: widget.customer?.city);
  late final TextEditingController _address = TextEditingController(text: widget.customer?.address);
  late final TextEditingController _creditLimit = TextEditingController(
    text: widget.customer?.creditLimitBase,
  );
  late final TextEditingController _terms = TextEditingController(
    text: widget.customer?.paymentTermsDays?.toString(),
  );
  late final TextEditingController _taxNumber = TextEditingController(
    text: widget.customer?.taxNumber,
  );
  late final TextEditingController _notes = TextEditingController(text: widget.customer?.notes);

  late CustomerType _type = widget.customer?.type ?? CustomerType.retail;

  bool get _isEdit => widget.customer != null;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _code,
      _name,
      _contact,
      _phone,
      _email,
      _city,
      _address,
      _creditLimit,
      _terms,
      _taxNumber,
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
    final bool canWrite = permissions?.can(Permission.salesWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.customers_edit : l10n.customers_new)),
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
                  BkdSectionHeader(title: l10n.customers_type),
                  const SizedBox(height: BkdSpacing.xs),
                  BkdSegmentedSwitch<CustomerType>(
                    segments: <BkdSegment<CustomerType>>[
                      for (final type in CustomerType.values)
                        BkdSegment<CustomerType>(value: type, label: customerTypeLabel(l10n, type)),
                    ],
                    selected: _type,
                    onChanged: (value) => setState(() => _type = value),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        BkdTextField(
                          key: const Key('customer_code'),
                          controller: _code,
                          label: l10n.customers_code,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: (value) => _validateCode(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('customer_name'),
                          controller: _name,
                          label: l10n.customers_name,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(160),
                          ],
                          validator: (value) => _required(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _contact,
                          label: l10n.customers_contact,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _phone,
                          label: l10n.customers_phone,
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
                          label: l10n.customers_email,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          validator: (value) => _validateEmail(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _city,
                          label: l10n.customers_city,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(80),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _address,
                          label: l10n.customers_address,
                          maxLines: 2,
                          minLines: 1,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(4000),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _creditLimit,
                          label: l10n.customers_creditLimit,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                            LengthLimitingTextInputFormatter(19),
                          ],
                          validator: (value) => _validateAmount(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _terms,
                          label: l10n.customers_paymentTerms,
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          validator: (value) => _validateTerms(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _taxNumber,
                          label: l10n.customers_taxNumber,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(40),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          controller: _notes,
                          label: l10n.customers_notes,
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
                    key: const Key('customer_save'),
                    label: l10n.customers_save,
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

  /// Builds the write the form currently holds; an empty field is absent.
  CustomerWrite _write() => CustomerWrite(
    code: _code.text.trim(),
    type: _type,
    name: _name.text.trim(),
    contactName: _optional(_contact),
    phone: _optional(_phone),
    email: _optional(_email),
    address: _optional(_address),
    city: _optional(_city),
    creditLimitBase: _optional(_creditLimit),
    paymentTermsDays: int.tryParse(_terms.text.trim()),
    taxNumber: _optional(_taxNumber),
    notes: _optional(_notes),
  );

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save(String idempotencyKey) async {
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final l10n = AppLocalizations.of(context);
    final CustomerWrites writes = ref.read(customerWritesProvider);
    try {
      final Customer saved = _isEdit
          ? await writes.update(
              widget.customer!.customerId,
              _write(),
              idempotencyKey: idempotencyKey,
            )
          : await writes.create(_write(), idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, _isEdit ? l10n.customers_updated : l10n.customers_created);
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.customer(saved.customerId));
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        failure is AppFailure && failure.message != null ? failure.message! : l10n.error_unexpected,
      );
      rethrow;
    }
  }

  String? _required(AppLocalizations l10n, String? value) =>
      (value == null || value.trim().isEmpty) ? l10n.customers_fieldRequired : null;

  String? _validateCode(AppLocalizations l10n, String? value) {
    final String code = value?.trim() ?? '';
    if (code.isEmpty) return l10n.customers_fieldRequired;
    if (!CustomerWrite.codePattern.hasMatch(code)) return l10n.customers_fieldCode;
    return null;
  }

  String? _validatePhone(AppLocalizations l10n, String? value) {
    final String phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (phone.replaceAll(RegExp(r'\D'), '').length < 6) return l10n.customers_fieldPhone;
    return null;
  }

  String? _validateEmail(AppLocalizations l10n, String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final bool valid = RegExp(
      r"^(?:[A-Za-z0-9_'+.-]+)@(?:[A-Za-z0-9][A-Za-z0-9-]*\.)+[A-Za-z]{2,}$",
    ).hasMatch(email);
    return valid ? null : l10n.customers_fieldEmail;
  }

  String? _validateAmount(AppLocalizations l10n, String? value) {
    final String amount = value?.trim() ?? '';
    if (amount.isEmpty) return null;
    return CustomerWrite.amountPattern.hasMatch(amount) ? null : l10n.customers_fieldAmount;
  }

  String? _validateTerms(AppLocalizations l10n, String? value) {
    final String terms = value?.trim() ?? '';
    if (terms.isEmpty) return null;
    final int? days = int.tryParse(terms);
    if (days == null || days < 0 || days > 365) return l10n.customers_fieldTerms;
    return null;
  }
}
