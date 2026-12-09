import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The generated `AppLocalizations` is code the app depends on, so it is
/// exercised like any other: the delegate resolves, every locale answers every
/// string, and an unsupported locale fails loudly instead of silently falling
/// back to English copy on an Arabic screen.
void main() {
  test('the delegate supports Arabic and English and reloads', () async {
    final delegate = AppLocalizations.delegate;

    expect(AppLocalizations.supportedLocales, containsAll(const [Locale('ar'), Locale('en')]));
    expect(delegate.isSupported(const Locale('ar')), isTrue);
    expect(delegate.isSupported(const Locale('en')), isTrue);
    expect(delegate.isSupported(const Locale('fr')), isFalse);
    expect(await delegate.load(const Locale('ar')), isA<AppLocalizations>());
  });

  test('both locales load every string', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    for (final strings in [ar, en]) {
      for (final value in [
        strings.app_title,
        strings.common_actionRetry,
        strings.common_actionCancel,
        strings.common_loading,
        strings.common_empty,
        strings.common_offline,
        strings.common_forbidden,
        strings.common_actionClear,
        strings.common_searchHint,
        strings.common_reasonHint,
        strings.common_reasonRequired(3),
        strings.common_loadMore,
        strings.common_noMore,
        strings.common_askAdmin,
        strings.error_unexpected,
        strings.error_unknownCode,
        strings.error_supportCode('c-1'),
        strings.error_network,
        strings.error_timeout,
        strings.error_unauthorized,
        strings.error_rateLimited,
        strings.time_justNow,
        strings.time_minutesAgo(3),
        strings.time_hoursAgo(2),
        strings.time_yesterday,
        strings.diagnostics_title,
        strings.diagnostics_app,
        strings.diagnostics_environment,
        strings.diagnostics_api,
        strings.diagnostics_config,
        strings.diagnostics_connectivity,
        strings.diagnostics_supportCodes,
        strings.diagnostics_noCodes,
        strings.diagnostics_share,
        strings.diagnostics_generated,
        strings.diagnostics_action,
        strings.diagnostics_copied,
        strings.nav_catalogue,
        strings.nav_orders,
        strings.nav_statement,
        strings.nav_account,
        strings.welcome_headline,
        strings.welcome_body,
        strings.welcome_sign_in,
        strings.welcome_create_account,
        strings.startup_loading,
        strings.startup_failed_title,
        strings.startup_failed_body,
        strings.update_required_title,
        strings.update_required_body('1.2.3'),
        strings.update_current_version('1.0.0'),
        strings.auth_login_title,
        strings.auth_login_intro,
        strings.auth_login_submit,
        strings.auth_login_no_account,
        strings.auth_register_title,
        strings.auth_register_intro,
        strings.auth_register_email,
        strings.auth_register_email_hint,
        strings.auth_register_email_required,
        strings.auth_register_email_invalid,
        strings.auth_register_email_tooLong(254),
        strings.auth_register_full_name,
        strings.auth_register_full_name_hint,
        strings.auth_register_full_name_required,
        strings.auth_register_full_name_invalid,
        strings.auth_register_full_name_tooLong(120),
        strings.auth_register_phone,
        strings.auth_register_phone_hint,
        strings.auth_register_phone_required,
        strings.auth_register_phone_invalid,
        strings.auth_register_country,
        strings.auth_register_country_search,
        strings.auth_register_locale,
        strings.auth_register_locale_helper,
        strings.auth_register_submit,
        strings.auth_register_existing,
        strings.auth_register_have_account,
        strings.auth_register_sign_in,
        strings.auth_otp_title,
        strings.auth_otp_for_email('you@example.com'),
        strings.auth_otp_intro,
        strings.auth_otp_code_label,
        strings.auth_otp_code_helper,
        strings.auth_otp_code_required,
        strings.auth_otp_code_invalid,
        strings.auth_otp_submit,
        strings.auth_otp_resend,
        strings.auth_otp_resend_in(30),
        strings.auth_otp_attempts_left(3),
        strings.auth_otp_locked(60),
        strings.auth_otp_rate_limited(30),
        strings.auth_otp_change_email,
        strings.auth_otp_missing_email,
        strings.gate_preparing_title,
        strings.gate_preparing_body,
        strings.gate_preparing_timeout_body,
        strings.gate_pending_title,
        strings.gate_pending_body,
        strings.gate_blocked_title,
        strings.gate_blocked_body,
        strings.catalogue_placeholder,
        strings.orders_placeholder,
        strings.statement_placeholder,
        strings.account_user_id,
        strings.account_role,
        strings.account_diagnostics,
        strings.account_sign_out,
        strings.route_not_found_title,
        strings.route_not_found_body,
        strings.gate_check_again,
        strings.account_load_failed_title,
        strings.account_load_failed_body,
        strings.onboarding_page_of(1, 3),
        strings.onboarding_skip,
        strings.onboarding_next,
        strings.onboarding_start,
        strings.onboarding_catalogue_title,
        strings.onboarding_catalogue_body,
        strings.onboarding_orders_title,
        strings.onboarding_orders_body,
        strings.onboarding_statement_title,
        strings.onboarding_statement_body,
        strings.splash_tagline,
        strings.account_settings,
        strings.settings_title,
        strings.settings_language,
        strings.settings_language_helper,
        strings.settings_appearance,
        strings.settings_appearance_helper,
        strings.settings_theme_system,
        strings.settings_theme_light,
        strings.settings_theme_dark,
        strings.settings_numbers_note,
        strings.settings_app_lock,
        strings.settings_app_lock_helper,
        strings.settings_app_lock_enabled,
        strings.settings_app_lock_enabled_helper,
        strings.settings_app_lock_background,
        strings.settings_app_lock_background_helper,
        strings.settings_app_lock_inactivity,
        strings.settings_app_lock_inactivity_helper,
        strings.settings_app_lock_immediately,
        strings.settings_app_lock_minutes(2),
        strings.settings_app_lock_device_note,
        strings.staff_lock_title,
        strings.staff_lock_body,
        strings.staff_lock_unlock,
        strings.staff_lock_prompt_reason,
        strings.staff_lock_failed,
        strings.staff_lock_sign_out,
        strings.staff_app_title,
        strings.staff_splash_tagline,
        strings.staff_home_heading,
        strings.staff_home_subtitle,
        strings.staff_home_environment,
        strings.staff_home_origin,
        strings.staff_home_open_module,
        strings.staff_action_go_home,
        strings.staff_modules_title,
        strings.staff_modules_empty,
        strings.staff_module_placeholder_body('sales'),
        strings.staff_module_home,
        strings.staff_module_sales,
        strings.staff_module_inventory,
        strings.staff_module_production,
        strings.staff_module_procurement,
        strings.staff_module_hr,
        strings.staff_module_finance,
        strings.staff_module_admin,
        strings.staff_module_more,
        strings.staff_more_title,
        strings.staff_more_settings,
        strings.staff_more_account,
        strings.staff_more_role('admin'),
        strings.staff_sign_out,
        strings.staff_sign_out_confirm_title,
        strings.staff_sign_out_confirm_body,
        strings.staff_not_allowed_title,
        strings.staff_not_allowed_body('sales'),
        strings.staff_not_allowed_retry,
        strings.staff_only_title,
        strings.staff_only_body,
        strings.staff_login_title,
        strings.staff_login_intro,
        strings.staff_role_admin,
        strings.staff_role_staff,
        strings.staff_role_customer,
        strings.staff_permission_count(3),
        strings.staff_onboarding_dashboard_title,
        strings.staff_onboarding_dashboard_body,
        strings.staff_onboarding_sales_title,
        strings.staff_onboarding_sales_body,
        strings.staff_onboarding_inventory_title,
        strings.staff_onboarding_inventory_body,
        strings.support_call_factory,
        strings.support_email_factory,
        strings.support_open_failed,
      ]) {
        expect(value.trim(), isNotEmpty, reason: '${strings.localeName}: $value');
      }
    }
    expect(ar.app_title, 'بكداش');
    expect(en.app_title, 'Bkdash');
    expect(ar.localeName, 'ar');
    expect(en.localeName, 'en');
  });

  test('an unsupported locale throws instead of showing the wrong language', () {
    expect(() => lookupAppLocalizations(const Locale('fr')), throwsA(isA<FlutterError>()));
  });

  testWidgets('a widget picks the Arabic strings from the locale', (tester) async {
    late String title;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('ar'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            title = AppLocalizations.of(context).app_title;
            return Text(title, textDirection: TextDirection.rtl);
          },
        ),
      ),
    );

    expect(title, 'بكداش');
    expect(find.text('بكداش'), findsOneWidget);
  });
}
