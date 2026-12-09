import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../preferences/application/preferences_controller.dart';
import '../../preferences/domain/app_preferences.dart';
import '../application/registration_service.dart';
import '../domain/registration.dart';
import 'phone_country_picker.dart';

/// The registration form of design/02: email, full name and phone in E.164,
/// then the account's message language.
///
/// Validation mirrors the contract (see [RegistrationRules]) so a typo is
/// answered without a round trip; a `400` still lands on the fields the server
/// named, because the server is the authority. A duplicate identity is a
/// field error plus a sign-in shortcut, never a dead end.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _fullName = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  /// The server's messages by field, kept until that field changes.
  final Map<RegistrationField, String> _serverErrors = <RegistrationField, String>{};

  PhoneCountry _country = PhoneCountry.syria;
  late RegistrationLocale _locale;
  bool _submitting = false;
  RegistrationDuplicate? _duplicate;

  @override
  void initState() {
    super.initState();
    // The messages default to the language the person is already reading; the
    // control below changes only the account's locale, not the app's UI.
    _locale = switch (ref.read(preferencesProvider).language) {
      AppLanguage.ar => RegistrationLocale.ar,
      AppLanguage.en => RegistrationLocale.en,
    };
  }

  @override
  void dispose() {
    _email.dispose();
    _fullName.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.auth_register_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: AutofillGroup(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    BkdSpacing.md,
                    BkdSpacing.md,
                    BkdSpacing.md,
                    BkdSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      BkdIllustrationView(illustration: BkdIllustration.authRegister, height: 140),
                      const SizedBox(height: BkdSpacing.md),
                      Text(
                        l10n.auth_register_intro,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: BkdSpacing.lg),
                      BkdTextField(
                        key: const Key('register_email'),
                        controller: _email,
                        label: l10n.auth_register_email,
                        hint: l10n.auth_register_email_hint,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.email],
                        autocorrect: false,
                        enabled: !_submitting,
                        validator: _validateEmail,
                        onChanged: (_) => _clearServerError(RegistrationField.email),
                      ),
                      const SizedBox(height: BkdSpacing.md),
                      BkdTextField(
                        key: const Key('register_full_name'),
                        controller: _fullName,
                        label: l10n.auth_register_full_name,
                        hint: l10n.auth_register_full_name_hint,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const <String>[AutofillHints.name],
                        autocorrect: false,
                        enabled: !_submitting,
                        validator: _validateFullName,
                        onChanged: (_) => _clearServerError(RegistrationField.fullName),
                      ),
                      const SizedBox(height: BkdSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _CountryButton(
                            country: _country,
                            enabled: !_submitting,
                            onPressed: _pickCountry,
                          ),
                          const SizedBox(width: BkdSpacing.sm),
                          Expanded(
                            child: BkdTextField(
                              key: const Key('register_phone'),
                              controller: _phone,
                              label: l10n.auth_register_phone,
                              hint: l10n.auth_register_phone_hint,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9+()\-\s]')),
                              ],
                              autofillHints: const <String>[AutofillHints.telephoneNumber],
                              enabled: !_submitting,
                              validator: _validatePhone,
                              onChanged: (_) => _clearServerError(RegistrationField.phone),
                              onSubmitted: (_) => _submit(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BkdSpacing.lg),
                      Text(l10n.auth_register_locale, style: theme.textTheme.labelLarge),
                      const SizedBox(height: BkdSpacing.xs),
                      BkdSegmentedSwitch<RegistrationLocale>(
                        segments: <BkdSegment<RegistrationLocale>>[
                          BkdSegment<RegistrationLocale>(
                            value: RegistrationLocale.ar,
                            label: l10n.language_name_ar,
                          ),
                          BkdSegment<RegistrationLocale>(
                            value: RegistrationLocale.en,
                            label: l10n.language_name_en,
                          ),
                        ],
                        selected: _locale,
                        onChanged: (RegistrationLocale value) => setState(() => _locale = value),
                      ),
                      const SizedBox(height: BkdSpacing.xs),
                      Text(
                        l10n.auth_register_locale_helper,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (_duplicate != null) ...<Widget>[
                        const SizedBox(height: BkdSpacing.md),
                        _ExistingAccountNotice(onSignIn: _goToSignIn),
                      ],
                      const SizedBox(height: BkdSpacing.lg),
                      BkdButton(
                        key: const Key('register_submit'),
                        label: l10n.auth_register_submit,
                        expand: true,
                        loading: _submitting,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(l10n.auth_register_have_account, style: theme.textTheme.bodyMedium),
                          TextButton(
                            onPressed: _submitting ? null : _goToSignIn,
                            child: Text(l10n.auth_register_sign_in),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? raw) {
    final String? server = _serverErrors[RegistrationField.email];
    if (server != null) return server;

    final l10n = AppLocalizations.of(context);
    return switch (RegistrationRules.emailProblem(raw)) {
      null => null,
      EmailProblem.required => l10n.auth_register_email_required,
      EmailProblem.invalid => l10n.auth_register_email_invalid,
      EmailProblem.tooLong => l10n.auth_register_email_tooLong(RegistrationRules.maxEmailLength),
    };
  }

  String? _validateFullName(String? raw) {
    final String? server = _serverErrors[RegistrationField.fullName];
    if (server != null) return server;

    final l10n = AppLocalizations.of(context);
    return switch (RegistrationRules.nameProblem(raw)) {
      null => null,
      NameProblem.required => l10n.auth_register_full_name_required,
      NameProblem.tooLong => l10n.auth_register_full_name_tooLong(
        RegistrationRules.maxFullNameLength,
      ),
    };
  }

  String? _validatePhone(String? raw) {
    final String? server = _serverErrors[RegistrationField.phone];
    if (server != null) return server;

    final l10n = AppLocalizations.of(context);
    return switch (RegistrationRules.phoneProblem(callingCode: _country.callingCode, raw: raw)) {
      null => null,
      PhoneProblem.required => l10n.auth_register_phone_required,
      PhoneProblem.invalid => l10n.auth_register_phone_invalid,
    };
  }

  /// Forgets the server's message for [field] as soon as the person edits it.
  ///
  /// The form re-validates on interaction, so the client rule takes over at
  /// once; keeping the old server text would tell them the value is still the
  /// one that failed.
  void _clearServerError(RegistrationField field) {
    if (!_serverErrors.containsKey(field) && _duplicate == null) return;
    setState(() {
      _serverErrors.remove(field);
      _duplicate = null;
    });
  }

  Future<void> _pickCountry() async {
    final PhoneCountryPicker picker = ref.read(phoneCountryPickerProvider);
    final PhoneCountry? chosen = await picker(context);
    if (!mounted || chosen == null) return;

    setState(() {
      _country = chosen;
      _serverErrors.remove(RegistrationField.phone);
      _duplicate = null;
    });
    _formKey.currentState?.validate();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String? phone = RegistrationRules.toE164(
      callingCode: _country.callingCode,
      input: _phone.text,
    );
    if (phone == null) {
      // The field validator just accepted the pair, so this is only a race with
      // the country: surface it on the field rather than sending a bad body.
      setState(() {
        _serverErrors[RegistrationField.phone] = AppLocalizations.of(context)
            .auth_register_phone_invalid;
      });
      _formKey.currentState?.validate();
      return;
    }

    final RegistrationDraft draft = RegistrationDraft(
      email: _email.text.trim(),
      fullName: _fullName.text.trim(),
      phone: phone,
      locale: _locale,
    );
    final RegistrationService service = ref.read(registrationServiceProvider);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? from = _intendedFrom();

    setState(() => _submitting = true);
    final RegistrationResult result = await service.register(draft);
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (result) {
      case RegistrationAccepted():
        context.go(AppRoutes.otpFor(email: draft.email, from: from));
      case RegistrationFieldsRejected(:final Map<String, List<String>> issues, :final failure):
        _applyFieldRejection(issues, failure, l10n);
      case final RegistrationDuplicate duplicate:
        _applyDuplicate(duplicate, l10n);
      case RegistrationFailed(:final failure):
        BkdFailureBanner.show(context, failure, onRetry: _submit);
    }
  }

  /// Puts the server's field issues on the matching inputs.
  ///
  /// The contract's own message is English; the app shows its localised rule
  /// text for a field it knows, and the support code only for a path it does
  /// not, so even an unexpected issue is actionable without untranslatable
  /// copy.
  void _applyFieldRejection(
    Map<String, List<String>> issues,
    ValidationFailure failure,
    AppLocalizations l10n,
  ) {
    final List<String> unmapped = <String>[];
    bool mappedAny = false;
    setState(() {
      for (final String path in issues.keys) {
        final RegistrationField? field = RegistrationField.fromPath(path);
        if (field == null) {
          unmapped.add(path);
          continue;
        }
        mappedAny = true;
        _serverErrors[field] = switch (field) {
          RegistrationField.email => l10n.auth_register_email_invalid,
          RegistrationField.fullName => l10n.auth_register_full_name_invalid,
          RegistrationField.phone => l10n.auth_register_phone_invalid,
        };
      }
    });
    _formKey.currentState?.validate();
    // A 400 the form cannot put on a field must still say something; an empty
    // issues list would otherwise fail silently.
    if (!mappedAny || unmapped.isNotEmpty) BkdFailureBanner.show(context, failure);
  }

  void _applyDuplicate(RegistrationDuplicate duplicate, AppLocalizations l10n) {
    setState(() {
      _duplicate = duplicate;
      _serverErrors[duplicate.field] = ErrorMessageResolver(l10n)
          .forCode(duplicate.failure.businessCode);
    });
    _formKey.currentState?.validate();
  }

  void _goToSignIn() {
    context.go(AppRoutes.loginFor(_email.text.trim(), from: _intendedFrom()));
  }

  /// The signed-in destination the deep link carried to this form, or null.
  String? _intendedFrom() {
    return AppRoutes.intendedTarget(GoRouterState.of(context).uri.queryParameters['from']);
  }
}

/// The dial-code chooser beside the phone field.
class _CountryButton extends StatelessWidget {
  const _CountryButton({required this.country, required this.enabled, required this.onPressed});

  final PhoneCountry country;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: AppLocalizations.of(context).auth_register_country,
      child: OutlinedButton(
        key: const Key('register_country'),
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 56),
          padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.sm),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: scheme.surfaceContainerLow,
          side: BorderSide(color: scheme.outlineVariant),
          shape: const RoundedRectangleBorder(borderRadius: BkdRadii.mdAll),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // A dial code is read left-to-right even on an Arabic screen.
            Directionality(textDirection: TextDirection.ltr, child: Text(country.dialCode)),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

/// The sign-in shortcut shown when the email or phone is already registered.
class _ExistingAccountNotice extends StatelessWidget {
  const _ExistingAccountNotice({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(BkdSpacing.sm),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BkdRadii.mdAll),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
          const SizedBox(width: BkdSpacing.xs),
          Expanded(
            child: Text(
              l10n.auth_register_existing,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer),
            ),
          ),
          TextButton(
            key: const Key('register_sign_in_instead'),
            onPressed: onSignIn,
            style: TextButton.styleFrom(foregroundColor: scheme.onSecondaryContainer),
            child: Text(l10n.auth_register_sign_in),
          ),
        ],
      ),
    );
  }
}
