import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../auth/domain/email_rules.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/users_controller.dart';
import '../domain/staff_user.dart';
import 'admin_labels.dart';
import 'permissions_editor.dart';

/// The create user form of S9.1: a PENDING staff or admin account.
///
/// The contract requires an email, an E.164 phone and a full name; the initial
/// permissions apply to a STAFF account only, because an ADMIN holds the whole
/// catalogue implicitly.
class UserFormScreen extends ConsumerStatefulWidget {
  const UserFormScreen({super.key});

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  AdminUserRole _role = AdminUserRole.staff;
  String _locale = 'ar';
  Set<Permission> _selected = <Permission>{};

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canManage = permissions?.can(Permission.usersManage) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.admin_createTitle)),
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
                          key: const Key('admin_full_name'),
                          controller: _fullName,
                          label: l10n.admin_fullName,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                          validator: _validateName,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('admin_email'),
                          controller: _email,
                          label: l10n.admin_email,
                          keyboardType: TextInputType.emailAddress,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(EmailRules.maxLength),
                          ],
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('admin_phone'),
                          controller: _phone,
                          label: l10n.admin_phone,
                          keyboardType: TextInputType.phone,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(16),
                          ],
                          validator: _validatePhone,
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(l10n.admin_role, style: theme.textTheme.titleSmall),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        KeyedSubtree(
                          key: const Key('admin_role'),
                          child: BkdSegmentedSwitch<AdminUserRole>(
                            segments: <BkdSegment<AdminUserRole>>[
                              BkdSegment<AdminUserRole>(
                                value: AdminUserRole.staff,
                                label: adminRoleLabel(l10n, AdminUserRole.staff),
                              ),
                              BkdSegment<AdminUserRole>(
                                value: AdminUserRole.admin,
                                label: adminRoleLabel(l10n, AdminUserRole.admin),
                              ),
                            ],
                            selected: _role,
                            onChanged: (value) => setState(() => _role = value),
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(l10n.admin_locale, style: theme.textTheme.titleSmall),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        KeyedSubtree(
                          key: const Key('admin_locale'),
                          child: BkdSegmentedSwitch<String>(
                            segments: <BkdSegment<String>>[
                              BkdSegment<String>(value: 'ar', label: l10n.admin_localeAr),
                              BkdSegment<String>(value: 'en', label: l10n.admin_localeEn),
                            ],
                            selected: _locale,
                            onChanged: (value) => setState(() => _locale = value),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.md),
                  BkdCard(
                    child: _role == AdminUserRole.staff
                        ? AdminPermissionsEditor(
                            selected: _selected,
                            enabled: canManage,
                            onChanged: (next) => setState(() => _selected = next),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(l10n.admin_permissionsTitle, style: theme.textTheme.titleSmall),
                              const SizedBox(height: BkdSpacing.xs),
                              Text(
                                l10n.admin_permissionsAdminNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('admin_user_save'),
                    label: l10n.admin_createTitle,
                    icon: Icons.person_add_alt_outlined,
                    expand: true,
                    onSubmit: canManage ? _save : null,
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
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.admin_fieldRequired;
    if (name.length > 120) return l10n.admin_fieldName;
    return null;
  }

  String? _validateEmail(String? value) {
    final l10n = AppLocalizations.of(context);
    return switch (EmailRules.problem(value)) {
      null => null,
      EmailProblem.required => l10n.admin_fieldRequired,
      EmailProblem.invalid || EmailProblem.tooLong => l10n.admin_fieldEmail,
    };
  }

  String? _validatePhone(String? value) {
    final l10n = AppLocalizations.of(context);
    final String phone = value?.trim() ?? '';
    if (phone.isEmpty) return l10n.admin_fieldRequired;
    if (!AdminUserCreate.phonePattern.hasMatch(phone)) return l10n.admin_fieldPhone;
    return null;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final AdminUserCreate write = AdminUserCreate(
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      fullName: _fullName.text.trim(),
      role: _role,
      locale: _locale,
      permissions: _role == AdminUserRole.staff ? _selected : const <Permission>{},
    );
    try {
      await ref.read(adminWritesProvider).create(write, idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.admin_created);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.admin);
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, adminFailureMessage(l10n, failure));
      rethrow;
    }
  }
}
