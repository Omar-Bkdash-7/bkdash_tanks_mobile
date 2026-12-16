import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/workers_controller.dart';
import '../domain/worker.dart';
import 'hr_form_support.dart';
import 'hr_labels.dart';

/// The worker create and edit form of S7.1.
///
/// The validators mirror the contract's own shapes. The code is immutable after
/// creation, so the edit form shows it read-only and the update body never
/// carries it.
class WorkerFormScreen extends ConsumerWidget {
  const WorkerFormScreen({super.key, this.workerId});

  final String? workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = workerId;
    if (id == null) return const _WorkerForm(worker: null);

    final AsyncValue<Worker> worker = ref.watch(workerProvider(id));
    return switch (worker) {
      AsyncData<Worker>(:final value) => _WorkerForm(worker: value),
      AsyncError<Worker>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.workers_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<Worker>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<Worker>()
                : BkdAsyncFailure<Worker>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(workerProvider(id)),
                  ),
            builder: (context, value) => _WorkerForm(worker: value),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.workers_edit)),
        body: const BkdSkeletonList(itemCount: 6),
      ),
    };
  }
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

final class _WorkerForm extends ConsumerStatefulWidget {
  const _WorkerForm({required this.worker});

  final Worker? worker;

  @override
  ConsumerState<_WorkerForm> createState() => _WorkerFormState();
}

class _WorkerFormState extends ConsumerState<_WorkerForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _code = TextEditingController(text: widget.worker?.code);
  late final TextEditingController _fullName = TextEditingController(text: widget.worker?.fullName);
  late final TextEditingController _phone = TextEditingController(text: widget.worker?.phone);
  late final TextEditingController _jobTitle = TextEditingController(text: widget.worker?.jobTitle);
  late final TextEditingController _notes = TextEditingController(text: widget.worker?.notes);

  late BusinessDate? _hireDate = widget.worker?.hireDate;
  late BusinessDate? _terminationDate = widget.worker?.terminationDate;
  late WorkerStatus _status = widget.worker?.status ?? WorkerStatus.active;
  late PayType _payType = widget.worker?.payType ?? PayType.daily;
  late String? _payCurrency = widget.worker?.payCurrency;

  bool get _isEdit => widget.worker != null;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[_code, _fullName, _phone, _jobTitle, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _selectedCurrency(List<String> currencies) {
    return _payCurrency != null && currencies.contains(_payCurrency)
        ? _payCurrency!
        : currencies.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;
    final List<String> currencies = hrCurrencies(ref, include: widget.worker?.payCurrency);
    final String selectedCurrency = _selectedCurrency(currencies);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.workers_edit : l10n.workers_new)),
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
                          key: const Key('worker_code'),
                          controller: _code,
                          label: l10n.workers_code,
                          textCapitalization: TextCapitalization.characters,
                          enabled: !_isEdit,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: _validateCode,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('worker_full_name'),
                          controller: _fullName,
                          label: l10n.workers_fullName,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                          validator: _validateName,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('worker_phone'),
                          controller: _phone,
                          label: l10n.workers_phone,
                          keyboardType: TextInputType.phone,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: _validatePhone,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('worker_job_title'),
                          controller: _jobTitle,
                          label: l10n.workers_jobTitle,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(80),
                          ],
                          validator: _validateJobTitle,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        HrDateTile(
                          label: l10n.workers_hireDate,
                          date: _hireDate,
                          emptyText: l10n.workers_noDate,
                          pickKey: const Key('worker_hire_date'),
                          clearKey: const Key('worker_hire_date_clear'),
                          onPick: () => _pickDate(hire: true),
                          onClear: () => setState(() => _hireDate = null),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        HrDateTile(
                          label: l10n.workers_terminationDate,
                          date: _terminationDate,
                          emptyText: l10n.workers_noDate,
                          pickKey: const Key('worker_termination_date'),
                          clearKey: const Key('worker_termination_date_clear'),
                          onPick: () => _pickDate(hire: false),
                          onClear: () => setState(() => _terminationDate = null),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        DropdownButtonFormField<WorkerStatus>(
                          key: const Key('worker_status'),
                          initialValue: _status,
                          decoration: InputDecoration(labelText: l10n.workers_status),
                          items: <DropdownMenuItem<WorkerStatus>>[
                            for (final status in WorkerStatus.values)
                              DropdownMenuItem<WorkerStatus>(
                                value: status,
                                child: Text(workerStatusLabel(l10n, status)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _status = value);
                          },
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        KeyedSubtree(
                          key: const Key('worker_pay_type'),
                          child: BkdSegmentedSwitch<PayType>(
                            segments: <BkdSegment<PayType>>[
                              BkdSegment<PayType>(
                                value: PayType.daily,
                                label: l10n.workers_payTypeDaily,
                              ),
                              BkdSegment<PayType>(
                                value: PayType.monthly,
                                label: l10n.workers_payTypeMonthly,
                              ),
                            ],
                            selected: _payType,
                            onChanged: (value) => setState(() => _payType = value),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        DropdownButtonFormField<String>(
                          key: const Key('worker_pay_currency'),
                          initialValue: selectedCurrency,
                          decoration: InputDecoration(labelText: l10n.workers_payCurrency),
                          items: <DropdownMenuItem<String>>[
                            for (final currency in currencies)
                              DropdownMenuItem<String>(value: currency, child: Text(currency)),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _payCurrency = value);
                          },
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('worker_notes'),
                          controller: _notes,
                          label: l10n.workers_notes,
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
                    key: const Key('worker_save'),
                    label: l10n.workers_save,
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

  Future<void> _pickDate({required bool hire}) async {
    final BusinessDate today = currentBusinessDate(ref.read(clockProvider).now());
    final BusinessDate? current = hire ? _hireDate : _terminationDate;
    final BusinessDate? picked = await pickHrDate(
      context,
      initialDate: current,
      firstDate: BusinessDate(1980, 1, 1),
      lastDate: BusinessDate(today.year + 5, 1, 1),
      today: today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (hire) {
        _hireDate = picked;
      } else {
        _terminationDate = picked;
      }
    });
  }

  String? _validateCode(String? value) {
    final l10n = AppLocalizations.of(context);
    final String code = value?.trim() ?? '';
    if (code.isEmpty) return l10n.workers_fieldRequired;
    if (!WorkerWrite.codePattern.hasMatch(code)) return l10n.workers_fieldCode;
    return null;
  }

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context);
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.workers_fieldRequired;
    if (name.length > 120) return l10n.workers_fieldName;
    return null;
  }

  String? _validatePhone(String? value) {
    final l10n = AppLocalizations.of(context);
    final String phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;
    return phone.length > 20 ? l10n.workers_fieldPhone : null;
  }

  String? _validateJobTitle(String? value) {
    final l10n = AppLocalizations.of(context);
    final String title = value?.trim() ?? '';
    if (title.length > 80) return l10n.workers_fieldJobTitle;
    return null;
  }

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final List<String> currencies = hrCurrenciesFrom(
      ref.read(salesConfigProvider),
      include: widget.worker?.payCurrency,
    );
    final String payCurrency = _selectedCurrency(currencies);
    final WorkerWrite write = WorkerWrite(
      code: _code.text.trim(),
      fullName: _fullName.text.trim(),
      phone: _optional(_phone),
      jobTitle: _optional(_jobTitle),
      hireDate: _hireDate,
      terminationDate: _terminationDate,
      status: _status,
      payType: _payType,
      payCurrency: payCurrency,
      notes: _optional(_notes),
    );
    try {
      final Worker saved = _isEdit
          ? await ref
                .read(workerWritesProvider)
                .update(widget.worker!.workerId, write, idempotencyKey: idempotencyKey)
          : await ref.read(workerWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, _isEdit ? l10n.workers_updated : l10n.workers_created);
      if (_isEdit) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.worker(saved.workerId));
        }
      } else {
        context.pushReplacement(AppRoutes.worker(saved.workerId));
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, hrFailureMessage(l10n, failure));
      rethrow;
    }
  }
}
