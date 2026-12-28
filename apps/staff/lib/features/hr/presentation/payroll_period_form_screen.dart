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
import '../application/payroll_controller.dart';
import '../domain/payroll.dart';

/// The payroll period create form of S7.4: name, start date and end date.
class PayrollPeriodFormScreen extends ConsumerStatefulWidget {
  const PayrollPeriodFormScreen({super.key});

  @override
  ConsumerState<PayrollPeriodFormScreen> createState() => _PayrollPeriodFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _PayrollPeriodFormScreenState extends ConsumerState<PayrollPeriodFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();

  late BusinessDate _start = currentBusinessDate(ref.read(clockProvider).now());
  late BusinessDate _end = _start;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canWrite = permissions?.can(Permission.hrWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payroll_new)),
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
                          key: const Key('payroll_name'),
                          controller: _name,
                          label: l10n.payroll_name,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(60),
                          ],
                          validator: _validateName,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.payroll_startDate),
                          subtitle: Text(_start.iso8601),
                          trailing: IconButton(
                            key: const Key('payroll_start_date'),
                            tooltip: l10n.payroll_startDate,
                            icon: const Icon(Icons.event_outlined),
                            onPressed: () => _pickDate(start: true),
                          ),
                          onTap: () => _pickDate(start: true),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.payroll_endDate),
                          subtitle: Text(_end.iso8601),
                          trailing: IconButton(
                            key: const Key('payroll_end_date'),
                            tooltip: l10n.payroll_endDate,
                            icon: const Icon(Icons.event_outlined),
                            onPressed: () => _pickDate(start: false),
                          ),
                          onTap: () => _pickDate(start: false),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('payroll_save'),
                    label: l10n.payroll_create,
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

  String? _validateName(String? value) {
    final l10n = AppLocalizations.of(context);
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.payroll_needName;
    if (text.length > 60) return l10n.payroll_needName;
    return null;
  }

  Future<void> _pickDate({required bool start}) async {
    final DateTime localNow = ref.read(clockProvider).now().toLocal();
    final BusinessDate current = start ? _start : _end;
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(localNow.year + 5, 12, 31),
      initialDate: DateTime(current.year, current.month, current.day),
    );
    if (picked == null || !mounted) return;
    final BusinessDate date = currentBusinessDate(picked);
    setState(() {
      if (start) {
        _start = date;
      } else {
        _end = date;
      }
    });
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    if (_end.iso8601.compareTo(_start.iso8601) < 0) {
      BkdSnackBars.error(context, l10n.payroll_invalidRange);
      throw const _InvalidForm();
    }
    try {
      final PayrollPeriod period = await ref
          .read(payrollWritesProvider)
          .create(
            PayrollCreateWrite(name: _name.text.trim(), startDate: _start, endDate: _end),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.payroll_created);
      context.pushReplacement(AppRoutes.payrollPeriod(period.periodId));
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
}
