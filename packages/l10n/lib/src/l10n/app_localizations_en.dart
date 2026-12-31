// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'Bkdash';

  @override
  String get common_actionRetry => 'Retry';

  @override
  String get common_actionCancel => 'Cancel';

  @override
  String get common_exitTitle => 'Exit app?';

  @override
  String get common_exitBody => 'Do you want to close the app?';

  @override
  String get common_exitConfirm => 'Exit';

  @override
  String get common_loading => 'Loading…';

  @override
  String get common_empty => 'Nothing here yet';

  @override
  String get common_offline => 'No internet connection';

  @override
  String get offline_banner => 'Offline — showing saved data';

  @override
  String get offline_actionDisabled => 'This action needs an internet connection';

  @override
  String get common_forbidden => 'You do not have permission for this action';

  @override
  String get common_actionClear => 'Clear';

  @override
  String get common_searchHint => 'Search';

  @override
  String get common_reasonHint => 'Write the reason';

  @override
  String common_reasonRequired(int min) {
    return 'Enter a reason of at least $min characters';
  }

  @override
  String get common_loadMore => 'Load more';

  @override
  String get common_noMore => 'No more items';

  @override
  String get common_askAdmin => 'Ask an administrator for access';

  @override
  String get error_unexpected => 'Something went wrong';

  @override
  String get error_unknownCode => 'This message cannot be shown, please contact support';

  @override
  String error_supportCode(String code) {
    return 'Support code: $code';
  }

  @override
  String get error_network => 'Could not reach the server';

  @override
  String get error_timeout => 'The connection timed out, please retry';

  @override
  String get error_unauthorized => 'Your session ended, please sign in again';

  @override
  String get error_rateLimited => 'Too many attempts, please wait';

  @override
  String get time_justNow => 'just now';

  @override
  String time_minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String time_hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String get time_yesterday => 'yesterday';

  @override
  String get diagnostics_title => 'App diagnostics';

  @override
  String get diagnostics_app => 'App';

  @override
  String get diagnostics_environment => 'Environment';

  @override
  String get diagnostics_api => 'API';

  @override
  String get diagnostics_config => 'Contract';

  @override
  String get diagnostics_connectivity => 'Connectivity';

  @override
  String get diagnostics_supportCodes => 'Support codes';

  @override
  String get diagnostics_noCodes => 'No codes yet';

  @override
  String get diagnostics_share => 'Share with support';

  @override
  String get diagnostics_generated => 'Generated';

  @override
  String get diagnostics_action => 'App diagnostics';

  @override
  String get diagnostics_copied => 'Report copied';

  @override
  String get nav_catalogue => 'Catalogue';

  @override
  String get nav_orders => 'Orders';

  @override
  String get nav_statement => 'Statement';

  @override
  String get nav_account => 'Account';

  @override
  String get welcome_headline => 'Order from the factory';

  @override
  String get welcome_body => 'Your prices, orders and statement in one place.';

  @override
  String get welcome_sign_in => 'Sign in';

  @override
  String get welcome_create_account => 'Create an account';

  @override
  String get language_name_ar => 'العربية';

  @override
  String get language_name_en => 'English';

  @override
  String onboarding_page_of(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboarding_skip => 'Skip';

  @override
  String get onboarding_next => 'Next';

  @override
  String get onboarding_start => 'Get started';

  @override
  String get onboarding_catalogue_title => 'Factory prices, your catalogue';

  @override
  String get onboarding_catalogue_body =>
      'See the items and prices reserved for your account, with availability updated by the factory.';

  @override
  String get onboarding_orders_title => 'Order in a few taps';

  @override
  String get onboarding_orders_body =>
      'Build an order, choose pickup or delivery, and follow every status change from request to invoice.';

  @override
  String get onboarding_statement_title => 'Every order and payment, clear';

  @override
  String get onboarding_statement_body =>
      'Your running balance, invoices and payments in one statement you can share when you need it.';

  @override
  String get splash_tagline => 'Factory-direct wholesale, on your phone.';

  @override
  String get legal_terms_link => 'Terms of use';

  @override
  String get legal_privacy_link => 'Privacy policy';

  @override
  String get legal_open_failed => 'Could not open the link';

  @override
  String get support_call_factory => 'Call the factory';

  @override
  String get support_email_factory => 'Email the factory';

  @override
  String get support_open_failed => 'Could not open the contact app';

  @override
  String get startup_loading => 'Starting up…';

  @override
  String get startup_failed_title => 'The app could not start';

  @override
  String get startup_failed_body =>
      'We could not read the service configuration. Check your connection and try again.';

  @override
  String get startup_devServer_title => 'Server address';

  @override
  String get startup_devServer_body =>
      'This is a development build. If the phone cannot reach the address compiled into the build, enter the address of the machine running the backend on the same Wi-Fi network, then retry.';

  @override
  String get startup_devServer_label => 'API server URL';

  @override
  String get startup_devServer_action => 'Use this server';

  @override
  String get startup_devServer_invalid => 'Enter a valid address such as http://192.168.1.10:8081';

  @override
  String get startup_devServer_reset => 'Reset to build default';

  @override
  String get update_required_title => 'Update required';

  @override
  String update_required_body(String latest) {
    return 'This version is no longer supported. Install version $latest to continue.';
  }

  @override
  String update_current_version(String current) {
    return 'Your version: $current';
  }

  @override
  String get auth_login_title => 'Sign in';

  @override
  String get auth_register_title => 'Create an account';

  @override
  String get auth_login_intro => 'Enter your email and we will send you a sign-in code.';

  @override
  String get auth_login_submit => 'Send code';

  @override
  String get auth_login_no_account => 'New here?';

  @override
  String get auth_register_intro =>
      'Create your wholesale account. We will send a confirmation code to your email.';

  @override
  String get auth_register_email => 'Email';

  @override
  String get auth_register_email_hint => 'you@example.com';

  @override
  String get auth_register_email_required => 'Enter your email';

  @override
  String get auth_register_email_invalid => 'Enter a valid email address';

  @override
  String auth_register_email_tooLong(int max) {
    return 'Use an email no longer than $max characters';
  }

  @override
  String get auth_register_full_name => 'Full name';

  @override
  String get auth_register_full_name_hint => 'As it appears on your orders';

  @override
  String get auth_register_full_name_required => 'Enter your full name';

  @override
  String get auth_register_full_name_invalid => 'Check the name and try again';

  @override
  String auth_register_full_name_tooLong(int max) {
    return 'Use a name no longer than $max characters';
  }

  @override
  String get auth_register_phone => 'Phone number';

  @override
  String get auth_register_phone_hint => '999 123 456';

  @override
  String get auth_register_phone_required => 'Enter your phone number';

  @override
  String get auth_register_phone_invalid => 'Enter a valid international phone number';

  @override
  String get auth_register_country => 'Country code';

  @override
  String get auth_register_country_search => 'Search by name or code';

  @override
  String get phone_countryCode => 'Country code';

  @override
  String get phone_number => 'Phone number';

  @override
  String get phone_required => 'Enter a phone number';

  @override
  String get phone_invalid => 'Enter a valid phone number for the selected country';

  @override
  String get phone_countrySearch => 'Search by name or code';

  @override
  String get auth_register_locale => 'Message language';

  @override
  String get auth_register_locale_helper => 'We will send your account messages in this language.';

  @override
  String get auth_register_submit => 'Create account';

  @override
  String get auth_register_existing => 'This account already exists.';

  @override
  String get auth_register_have_account => 'Already have an account?';

  @override
  String get auth_register_sign_in => 'Sign in';

  @override
  String get auth_otp_title => 'Enter the code';

  @override
  String auth_otp_for_email(String email) {
    return 'Sign-in code for $email';
  }

  @override
  String get auth_otp_intro => 'Enter the code we sent to your email.';

  @override
  String get auth_otp_code_label => 'Code';

  @override
  String get auth_otp_code_helper => 'You can paste the code from the email.';

  @override
  String get auth_otp_code_required => 'Enter the code from the email';

  @override
  String get auth_otp_code_invalid => 'Enter the 4–10 digit code from the email';

  @override
  String get auth_otp_submit => 'Verify';

  @override
  String get auth_otp_resend => 'Resend code';

  @override
  String auth_otp_resend_in(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String auth_otp_attempts_left(int count) {
    return 'Incorrect code. Attempts left: $count';
  }

  @override
  String auth_otp_locked(int seconds) {
    return 'Too many incorrect attempts. Try again in $seconds seconds.';
  }

  @override
  String auth_otp_rate_limited(int seconds) {
    return 'Too many requests. Try again in $seconds seconds.';
  }

  @override
  String get auth_otp_change_email => 'Use a different email';

  @override
  String get auth_otp_missing_email => 'This link has no email address. Start again from sign in.';

  @override
  String get auth_session_revoked =>
      'Your session expired or was revoked. Sign in again to continue.';

  @override
  String get auth_session_refused =>
      'Your session could not be kept on this device. Sign in again to continue.';

  @override
  String get gate_preparing_title => 'Preparing your account';

  @override
  String get gate_preparing_body =>
      'This usually takes under a minute. We will move you on automatically.';

  @override
  String get gate_preparing_timeout_body =>
      'This is taking longer than usual. Try again in a moment.';

  @override
  String get gate_pending_title => 'Your account is under review';

  @override
  String get gate_pending_body =>
      'The sales team is reviewing your request. Ordering opens after approval.';

  @override
  String get gate_blocked_title => 'Account suspended';

  @override
  String get gate_blocked_body => 'Contact the sales team to find out why.';

  @override
  String get catalogue_placeholder => 'Products and your prices will appear here.';

  @override
  String get catalogue_searchHint => 'Search by name or SKU';

  @override
  String get catalogue_emptyTitle => 'No items yet';

  @override
  String get catalogue_emptyBody => 'Your price list has no items yet. Pull to refresh.';

  @override
  String get catalogue_noResultsTitle => 'No matches';

  @override
  String catalogue_noResultsBody(String query) {
    return 'No item matches \"$query\".';
  }

  @override
  String catalogue_available(String quantity) {
    return 'Available: $quantity';
  }

  @override
  String get catalogue_outOfStock => 'Out of stock';

  @override
  String get catalogue_availabilityUnknown => 'Availability unknown';

  @override
  String catalogue_fromPrice(String price) {
    return 'From $price';
  }

  @override
  String catalogue_updatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get catalogue_refreshFailed => 'Could not refresh. Showing saved prices.';

  @override
  String get catalogue_tierTitle => 'Quantity pricing';

  @override
  String catalogue_tierFrom(String quantity) {
    return 'From $quantity';
  }

  @override
  String get catalogue_quantity => 'Quantity';

  @override
  String get catalogue_quantityInvalid => 'Enter a quantity with up to 3 decimal places.';

  @override
  String get catalogue_decreaseQuantity => 'Decrease quantity';

  @override
  String get catalogue_increaseQuantity => 'Increase quantity';

  @override
  String get catalogue_estimate => 'Estimated total';

  @override
  String get catalogue_estimateNote =>
      'The factory confirms the final price when the order is placed.';

  @override
  String get catalogue_addToCart => 'Add to cart';

  @override
  String get catalogue_addedToCart => 'Added to cart';

  @override
  String get catalogue_cartFull => 'The cart is full.';

  @override
  String get catalogue_cannotAddOutOfStock =>
      'This item is out of stock and cannot be added to the cart.';

  @override
  String catalogue_exceedsStock(String quantity) {
    return 'Only $quantity is available.';
  }

  @override
  String get catalogue_unitPrice => 'Unit price';

  @override
  String get catalogue_itemUnavailable => 'This item is no longer in your price list.';

  @override
  String get catalogue_sku => 'SKU';

  @override
  String catalogue_priceList(String code) {
    return 'Price list: $code';
  }

  @override
  String get orders_placeholder => 'Your orders will appear here.';

  @override
  String get statement_title => 'Statement';

  @override
  String get statement_loadFailed => 'Could not load the statement';

  @override
  String get statement_opening => 'Opening balance';

  @override
  String get statement_closing => 'Closing balance';

  @override
  String get statement_entries => 'Entries';

  @override
  String statement_entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get statement_emptyTitle => 'No entries in this period';

  @override
  String get statement_emptyBody => 'Try another period or currency, or check again later.';

  @override
  String get statement_period => 'Period';

  @override
  String get statement_thisMonth => 'This month';

  @override
  String get statement_lastThirtyDays => 'Last 30 days';

  @override
  String get statement_lastNinetyDays => 'Last 90 days';

  @override
  String get statement_customRange => 'Custom range';

  @override
  String get statement_periodAll => 'All entries';

  @override
  String get statement_untilToday => 'today';

  @override
  String statement_periodFrom(String start) {
    return 'From $start';
  }

  @override
  String statement_periodRange(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get statement_runningBalance => 'Running balance';

  @override
  String get statement_entryOther => 'Other';

  @override
  String get statement_shareCsv => 'Share CSV';

  @override
  String statement_shareSubject(String currency) {
    return 'Statement ($currency)';
  }

  @override
  String get statement_shareFailed => 'Could not share the statement. Try again.';

  @override
  String get account_user_id => 'Account id';

  @override
  String get account_role => 'Role';

  @override
  String get account_diagnostics => 'App diagnostics';

  @override
  String get account_sign_out => 'Sign out';

  @override
  String get account_sign_out_confirm_title => 'Sign out of this account?';

  @override
  String get account_sign_out_confirm_body =>
      'The session ends and the data saved for this account on this device is removed.';

  @override
  String get account_delete => 'Delete account';

  @override
  String get account_delete_title => 'Delete your account';

  @override
  String get account_delete_intro =>
      'Before you continue, this is what deleting your account means:';

  @override
  String get account_delete_profile =>
      'Your name, phone, e-mail and address are removed from the customer profile.';

  @override
  String get account_delete_history =>
      'Orders, invoices and payments stay as the factory\'s financial record.';

  @override
  String get account_delete_sessions => 'Every session ends, including this phone.';

  @override
  String get account_delete_conditions =>
      'You can delete your account when you owe or are owed no balance, and no order is in progress.';

  @override
  String get account_delete_confirm_title => 'Permanently delete this account?';

  @override
  String get account_delete_confirm_body =>
      'This cannot be undone. Your profile is anonymised and this device is signed out.';

  @override
  String get account_delete_confirm_action => 'Delete account';

  @override
  String get account_delete_send_code => 'Send confirmation code';

  @override
  String account_delete_code_for(String email) {
    return 'Deletion confirmation code for $email';
  }

  @override
  String get account_delete_code_intro =>
      'Enter the code sent to your e-mail to confirm you own this account.';

  @override
  String get account_delete_email_helper => 'Use the e-mail you sign in with.';

  @override
  String get account_delete_submit => 'Delete my account';

  @override
  String get account_delete_retry => 'Try again';

  @override
  String get account_delete_balance_title => 'Balance not settled';

  @override
  String get account_delete_balance_body =>
      'The account still has a balance in some currency. Settle it with the factory, then try again.';

  @override
  String get account_delete_orders_title => 'Orders still open';

  @override
  String get account_delete_orders_body =>
      'An order is still in progress. Wait for it to finish or cancel it, then try again.';

  @override
  String get account_delete_staff_title => 'This account cannot be deleted here';

  @override
  String get account_delete_staff_body =>
      'Staff and admin accounts are retired by the factory administrator.';

  @override
  String get account_delete_other_account =>
      'That code belongs to a different account. Use the e-mail of the account you are signed in with.';

  @override
  String get account_delete_error_title => 'The deletion did not finish';

  @override
  String get account_delete_error_body =>
      'The request did not complete. Try again; if it keeps failing, contact support.';

  @override
  String get route_not_found_title => 'Page not found';

  @override
  String get route_not_found_body => 'The link you opened does not belong to this app.';

  @override
  String get gate_check_again => 'Check again';

  @override
  String get account_load_failed_title => 'Could not load your account';

  @override
  String get account_load_failed_body =>
      'Check your connection and try again. If it keeps happening, contact support.';

  @override
  String get account_settings => 'Language and appearance';

  @override
  String get account_customer_code => 'Customer code';

  @override
  String get account_contact_name => 'Contact name';

  @override
  String get account_phone => 'Phone';

  @override
  String get account_email => 'Email';

  @override
  String get account_address => 'Address';

  @override
  String get account_city => 'City';

  @override
  String get account_help => 'Help and legal';

  @override
  String get settings_title => 'Language and appearance';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_language_helper =>
      'The app starts in your device language. Choose another one here.';

  @override
  String get settings_appearance => 'Appearance';

  @override
  String get settings_appearance_helper => 'System follows your device\'s light or dark setting.';

  @override
  String get settings_theme_system => 'System';

  @override
  String get settings_theme_light => 'Light';

  @override
  String get settings_theme_dark => 'Dark';

  @override
  String get settings_numbers_note =>
      'Numbers are always shown with Latin digits (0-9), in every language.';

  @override
  String get settings_text_size => 'Text size';

  @override
  String get settings_text_size_helper =>
      'Text size follows your phone\'s display setting. Change it in your phone\'s settings.';

  @override
  String get settings_text_size_preview =>
      'Preview: orders, prices and the statement at this size.';

  @override
  String get settings_app_lock => 'App lock';

  @override
  String get settings_app_lock_helper =>
      'Ask for your fingerprint, face or screen lock when you return.';

  @override
  String get settings_app_lock_enabled => 'Lock the app';

  @override
  String get settings_app_lock_enabled_helper =>
      'On by default. The lock uses your phone\'s own screen lock.';

  @override
  String get settings_app_lock_background => 'After leaving the app';

  @override
  String get settings_app_lock_background_helper => 'Lock when you come back after this long.';

  @override
  String get settings_app_lock_inactivity => 'After inactivity';

  @override
  String get settings_app_lock_inactivity_helper =>
      'Lock when the screen has not been touched for this long.';

  @override
  String get settings_app_lock_immediately => 'Immediately';

  @override
  String settings_app_lock_minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get settings_app_lock_device_note =>
      'Set a screen lock on your phone to use the app lock.';

  @override
  String get staff_lock_title => 'App locked';

  @override
  String get staff_lock_body => 'Unlock with your phone\'s screen lock to continue.';

  @override
  String get staff_lock_unlock => 'Unlock';

  @override
  String get staff_lock_prompt_reason => 'Unlock Bkdash Staff';

  @override
  String get staff_lock_failed => 'That did not work. Try again.';

  @override
  String get staff_lock_sign_out => 'Sign out';

  @override
  String get staff_app_title => 'Bkdash Staff';

  @override
  String get staff_splash_tagline => 'Run the factory from your phone.';

  @override
  String get staff_home_heading => 'Staff workspace';

  @override
  String get staff_home_subtitle => 'Dashboard, sales and inventory in one place.';

  @override
  String get staff_home_environment => 'Environment';

  @override
  String get staff_home_origin => 'Server';

  @override
  String get customers_title => 'Customers';

  @override
  String get customers_searchHint => 'Search by name, code or phone';

  @override
  String get customers_empty => 'No customers';

  @override
  String get customers_emptyBody => 'Change the search or the filters, or add a new customer.';

  @override
  String get customers_detailTitle => 'Customer';

  @override
  String get customers_code => 'Code';

  @override
  String get customers_type => 'Type';

  @override
  String get customers_contact => 'Contact';

  @override
  String get customers_phone => 'Phone';

  @override
  String get customers_email => 'Email';

  @override
  String get customers_city => 'City';

  @override
  String get customers_creditLimit => 'Credit limit';

  @override
  String get customers_paymentTerms => 'Payment terms';

  @override
  String customers_paymentTermsDays(int days) {
    return '$days days';
  }

  @override
  String get customers_taxNumber => 'Tax number';

  @override
  String get customers_notes => 'Notes';

  @override
  String get customers_quickLinks => 'Quick links';

  @override
  String get customers_openOrders => 'Orders';

  @override
  String get customers_openInvoices => 'Invoices';

  @override
  String get customers_openStatement => 'Statement';

  @override
  String get customers_mergedNote => 'This account was merged into another one.';

  @override
  String get customers_typeWholesale => 'Wholesale';

  @override
  String get customers_typeRetail => 'Retail';

  @override
  String get customers_typeWalkIn => 'Walk-in';

  @override
  String get customers_statusPending => 'Pending approval';

  @override
  String get customers_statusActive => 'Active';

  @override
  String get customers_statusBlocked => 'Blocked';

  @override
  String get customers_statementTitle => 'Statement';

  @override
  String get customers_statementCurrency => 'Currency';

  @override
  String get customers_statementThisMonth => 'This month';

  @override
  String get customers_statementLastMonth => 'Last month';

  @override
  String get customers_statementLastThirtyDays => '30 days';

  @override
  String get customers_statementThisYear => 'This year';

  @override
  String get customers_statementAllTime => 'All';

  @override
  String get customers_statementCustom => 'Custom';

  @override
  String get customers_statementOpening => 'Opening balance';

  @override
  String get customers_statementClosing => 'Closing balance';

  @override
  String get customers_statementEntries => 'Entries';

  @override
  String get customers_statementEmpty => 'No entries in this period.';

  @override
  String get customers_statementShareCsv => 'Share CSV';

  @override
  String get customers_statementCsvCopied => 'The CSV is on the clipboard.';

  @override
  String get customers_statementCsvFailed => 'The CSV did not load. Try again.';

  @override
  String get customers_entryOpening => 'Opening balance';

  @override
  String get customers_entryInvoice => 'Invoice';

  @override
  String get customers_entryInvoiceCancel => 'Invoice cancelled';

  @override
  String get customers_entryPayment => 'Payment';

  @override
  String get customers_entryPaymentVoid => 'Payment voided';

  @override
  String get customers_entryReturnCredit => 'Return credit';

  @override
  String get customers_entryAdjustment => 'Adjustment';

  @override
  String get customers_entryWriteOff => 'Write-off';

  @override
  String get customers_statusMerged => 'Merged';

  @override
  String get customers_name => 'Name';

  @override
  String get customers_address => 'Address';

  @override
  String get customers_new => 'New customer';

  @override
  String get customers_edit => 'Edit customer';

  @override
  String get customers_save => 'Save';

  @override
  String get customers_created => 'Customer created';

  @override
  String get customers_updated => 'Customer saved';

  @override
  String get customers_fieldRequired => 'Required';

  @override
  String get customers_fieldCode => '1 to 20 letters, digits, dot, dash or underscore';

  @override
  String get customers_fieldPhone => 'The phone needs at least 6 digits';

  @override
  String get customers_fieldEmail => 'Enter a valid email';

  @override
  String get customers_fieldAmount => 'Up to 16 digits and 2 decimals';

  @override
  String get customers_fieldTerms => 'Enter 0 to 365 days';

  @override
  String get customers_approve => 'Approve';

  @override
  String get customers_approveTitle => 'Approve the customer';

  @override
  String get customers_approveBody =>
      'Approval unlocks the customer app account for this customer.';

  @override
  String get customers_approveLocale => 'Account language';

  @override
  String get customers_localeArabic => 'Arabic';

  @override
  String get customers_localeEnglish => 'English';

  @override
  String get customers_approved => 'Customer approved';

  @override
  String get customers_merge => 'Merge';

  @override
  String get customers_mergeTitle => 'Merge this customer';

  @override
  String get customers_mergeBody =>
      'The documents and the balance move to the survivor. This cannot be undone.';

  @override
  String get customers_mergeSearch => 'Survivor';

  @override
  String get customers_mergeSearchHint => 'Name, code or phone';

  @override
  String get customers_mergeNoMatch => 'No customer to merge into. Search again.';

  @override
  String customers_mergeConfirm(String code) {
    return 'Type the code $code to confirm';
  }

  @override
  String get customers_mergeCodeMismatch => 'The code does not match';

  @override
  String get customers_mergeAction => 'Merge accounts';

  @override
  String get customers_merged => 'The two customers are merged';

  @override
  String get customers_openingBalance => 'Opening balance';

  @override
  String get customers_openingBalanceTitle => 'Opening balance';

  @override
  String get customers_openingBalanceBody =>
      'One opening entry per currency. The amount is signed: a positive number is what the customer owes.';

  @override
  String get customers_openingAmount => 'Amount';

  @override
  String get customers_openingCurrency => 'Currency';

  @override
  String get customers_openingDate => 'Business date';

  @override
  String get customers_openingNote => 'Reason';

  @override
  String get customers_openingAllowNonEmpty => 'The ledger already moved; post it anyway';

  @override
  String get customers_openingAction => 'Post the opening balance';

  @override
  String get customers_openingPosted => 'Opening balance posted';

  @override
  String get invoices_title => 'Invoices';

  @override
  String get invoices_searchHint => 'Search by number or customer';

  @override
  String get invoices_empty => 'No invoices';

  @override
  String get invoices_emptyBody => 'Change the search or the filters, or add an invoice.';

  @override
  String get invoices_new => 'New invoice';

  @override
  String get invoices_create => 'Create the invoice';

  @override
  String get invoices_created => 'Invoice created as a draft';

  @override
  String get invoices_fromOrder => 'From order';

  @override
  String get invoices_customer => 'Customer';

  @override
  String get invoices_currency => 'Currency';

  @override
  String get invoices_rate => 'Exchange rate';

  @override
  String get invoices_rateHint => 'Base units for one unit of this currency';

  @override
  String invoices_officialRate(String rate) {
    return 'Official rate: $rate';
  }

  @override
  String get invoices_deliveryMethod => 'Delivery';

  @override
  String get invoices_lines => 'Lines';

  @override
  String get invoices_manualPrice => 'Manual price';

  @override
  String get invoices_manualPriceHint => 'Leave empty to use the customer\'s price list';

  @override
  String get invoices_manualPriceReason => 'Reason for the manual price';

  @override
  String get invoices_manualPriceReasonRequired => 'Write the reason for the manual price';

  @override
  String get invoices_totals => 'Totals';

  @override
  String get invoices_subtotal => 'Subtotal';

  @override
  String get invoices_discount => 'Discount';

  @override
  String get invoices_tax => 'Tax';

  @override
  String get invoices_deliveryFee => 'Delivery fee';

  @override
  String get invoices_total => 'Total';

  @override
  String get invoices_totalBase => 'Total in base currency';

  @override
  String get invoices_paid => 'Paid';

  @override
  String get invoices_note => 'Note';

  @override
  String get invoices_dueDate => 'Due date';

  @override
  String get invoices_order => 'Order';

  @override
  String get invoices_openOrder => 'Open the order';

  @override
  String get invoices_statusDraft => 'Draft';

  @override
  String get invoices_statusConfirming => 'Confirming';

  @override
  String get invoices_statusConfirmed => 'Confirmed';

  @override
  String get invoices_statusRejected => 'Rejected';

  @override
  String get invoices_statusCancelled => 'Cancelled';

  @override
  String get invoices_paymentUnpaid => 'Unpaid';

  @override
  String get invoices_paymentPartial => 'Partly paid';

  @override
  String get invoices_paymentPaid => 'Paid';

  @override
  String get invoices_deliveryNotRequired => 'No delivery';

  @override
  String get invoices_deliveryPending => 'Delivery pending';

  @override
  String get invoices_deliveryDelivered => 'Delivered';

  @override
  String get invoices_draftNote => 'A draft is not a debt yet. Confirming it is the next step.';

  @override
  String get invoices_confirm => 'Confirm the invoice';

  @override
  String get invoices_confirming => 'Confirming. The stock check is running.';

  @override
  String get invoices_cancel => 'Cancel the invoice';

  @override
  String get invoices_cancelBody =>
      'Cancelling reverses the debt and returns the stock. The reason is kept.';

  @override
  String get invoices_cancelled => 'Invoice cancelled';

  @override
  String get invoices_creditOverride => 'Override the credit limit';

  @override
  String get invoices_creditOverrideHint => 'Only when a manager approved the sale.';

  @override
  String get invoices_rejectedHint => 'The stock check refused this invoice.';

  @override
  String get invoices_rejectedFix =>
      'Check the stock, or take a payment first, then confirm again.';

  @override
  String get orders_title => 'Orders';

  @override
  String get orders_searchHint => 'Search by number or customer';

  @override
  String get orders_empty => 'No orders';

  @override
  String get orders_emptyBody => 'Change the search or the filters, or add an order.';

  @override
  String get orders_new => 'New order';

  @override
  String get orders_customer => 'Customer';

  @override
  String get orders_statusDraft => 'Draft';

  @override
  String get orders_statusRequested => 'Requested';

  @override
  String get orders_statusConfirmed => 'Confirmed';

  @override
  String get orders_statusPartiallyInvoiced => 'Partly invoiced';

  @override
  String get orders_statusInvoiced => 'Invoiced';

  @override
  String get orders_statusCancelled => 'Cancelled';

  @override
  String get orders_statusRejected => 'Rejected';

  @override
  String get orders_sourceStaff => 'Staff';

  @override
  String get orders_sourceCustomerApp => 'Customer app';

  @override
  String get orders_customerAppFlag => 'From the customer app';

  @override
  String get orders_reservation => 'Stock';

  @override
  String get orders_reservationNotRequired => 'No stock check';

  @override
  String get orders_reservationPending => 'Checking the stock';

  @override
  String get orders_reservationApplied => 'Stock reserved';

  @override
  String get orders_reservationFailed => 'The stock check failed';

  @override
  String get orders_reservationFailedHint => 'Contact the customer and retry later.';

  @override
  String get orders_lines => 'Lines';

  @override
  String orders_lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
      zero: 'No lines',
    );
    return '$_temp0';
  }

  @override
  String get orders_item => 'Item';

  @override
  String get orders_quantity => 'Quantity';

  @override
  String get orders_addLine => 'Add a line';

  @override
  String get orders_currency => 'Currency';

  @override
  String get orders_deliveryMethod => 'Delivery';

  @override
  String get orders_pickup => 'Pickup';

  @override
  String get orders_deliver => 'Delivery';

  @override
  String get orders_requestedFor => 'Requested delivery';

  @override
  String get orders_orderDate => 'Order date';

  @override
  String get orders_subtotal => 'Subtotal';

  @override
  String get orders_discount => 'Discount';

  @override
  String get orders_tax => 'Tax';

  @override
  String get orders_deliveryFee => 'Delivery fee';

  @override
  String get orders_total => 'Total';

  @override
  String get orders_totalBase => 'Total in base currency';

  @override
  String get orders_notes => 'Customer note';

  @override
  String get orders_internalNote => 'Internal note';

  @override
  String get orders_confirm => 'Confirm';

  @override
  String get orders_reject => 'Reject';

  @override
  String get orders_cancel => 'Cancel order';

  @override
  String get orders_rejectBody => 'The customer sees this reason. It stays on the order.';

  @override
  String get orders_cancelBody => 'Cancelling releases the stock hold. The reason is kept.';

  @override
  String get orders_confirmed => 'Order confirmed';

  @override
  String get orders_rejected => 'Order rejected';

  @override
  String get orders_cancelled => 'Order cancelled';

  @override
  String get orders_create => 'Create the order';

  @override
  String get orders_created => 'Order created as a draft';

  @override
  String get orders_customerHint => 'Name, code or phone';

  @override
  String get orders_noCustomer => 'Choose a customer';

  @override
  String get orders_noLines => 'Add at least one line';

  @override
  String get orders_fieldQty => 'Enter a quantity with up to 15 digits and 3 decimals';

  @override
  String get priceLists_title => 'Price lists';

  @override
  String get priceLists_searchHint => 'Search by code or name';

  @override
  String get priceLists_empty => 'No price lists';

  @override
  String get priceLists_emptyBody => 'Change the search, or add a price list.';

  @override
  String get priceLists_new => 'New price list';

  @override
  String get priceLists_editList => 'Edit price list';

  @override
  String get priceLists_code => 'Code';

  @override
  String get priceLists_name => 'Name';

  @override
  String get priceLists_default => 'Default';

  @override
  String get priceLists_active => 'Active';

  @override
  String get priceLists_inactive => 'Inactive';

  @override
  String get priceLists_yes => 'Yes';

  @override
  String get priceLists_no => 'No';

  @override
  String get priceLists_save => 'Save';

  @override
  String get priceLists_saved => 'Price list saved';

  @override
  String get priceLists_tiers => 'Tiers';

  @override
  String get priceLists_noTiers => 'No tier yet';

  @override
  String get priceLists_noTiersBody => 'Add a tier to set a price for an item.';

  @override
  String get priceLists_addTier => 'Add tier';

  @override
  String get priceLists_item => 'Item';

  @override
  String get priceLists_itemHint => 'SKU or name';

  @override
  String get priceLists_noItem => 'No item found';

  @override
  String get priceLists_minQty => 'From quantity';

  @override
  String get priceLists_unitPrice => 'Unit price';

  @override
  String get priceLists_removeTier => 'Remove this tier?';

  @override
  String get priceLists_remove => 'Remove';

  @override
  String get priceLists_tierSaved => 'Tier saved';

  @override
  String get priceLists_tierRemoved => 'Tier removed';

  @override
  String get priceLists_catalogueForbidden =>
      'You cannot read the catalogue, so item search is not available.';

  @override
  String get priceLists_fieldRequired => 'Required';

  @override
  String get priceLists_fieldCode => '1 to 20 letters, digits, dot, dash or underscore';

  @override
  String get priceLists_fieldQty => 'Up to 15 digits and 3 decimals';

  @override
  String get priceLists_fieldPrice => 'Up to 12 digits and 6 decimals';

  @override
  String get dashboard_title => 'Dashboard';

  @override
  String dashboard_asOf(String time) {
    return 'As of $time';
  }

  @override
  String get dashboard_partUnavailable =>
      'This section is temporarily unavailable. Try again shortly.';

  @override
  String get dashboard_receivables => 'Receivables';

  @override
  String get dashboard_payables => 'Payables';

  @override
  String get dashboard_stockValue => 'Stock value';

  @override
  String get dashboard_cash => 'Cash';

  @override
  String get dashboard_todaySales => 'Today\'s sales';

  @override
  String dashboard_customerCount(int count) {
    return 'Customers: $count';
  }

  @override
  String dashboard_overLimit(int count) {
    return 'Over limit: $count';
  }

  @override
  String dashboard_itemCount(int count) {
    return 'Items: $count';
  }

  @override
  String dashboard_lowStock(int count) {
    return 'Low stock: $count';
  }

  @override
  String get dashboard_forbidden => 'The dashboard needs the reports permission.';

  @override
  String get home_queue_title => 'Action queue';

  @override
  String home_queue_orders(int count) {
    return 'Orders waiting for confirmation: $count';
  }

  @override
  String home_queue_customers(int count) {
    return 'Customers waiting for approval: $count';
  }

  @override
  String home_queue_drafts(int count) {
    return 'Drafts: $count';
  }

  @override
  String get home_queue_allClear => 'Nothing is waiting for you now.';

  @override
  String get home_queue_unavailable => 'The action queue could not be read.';

  @override
  String get home_quick_title => 'Quick actions';

  @override
  String get home_quick_newInvoice => 'New invoice';

  @override
  String get home_quick_recordPayment => 'Record payment';

  @override
  String get home_quick_cashSale => 'Cash sale';

  @override
  String get home_quick_stockCheck => 'Stock check';

  @override
  String get home_quick_attendance => 'Attendance';

  @override
  String get staff_onboarding_dashboard_title => 'Your factory at a glance';

  @override
  String get staff_onboarding_dashboard_body =>
      'See today\'s sales, orders and production progress as soon as you sign in.';

  @override
  String get staff_onboarding_sales_title => 'Take orders and record payments';

  @override
  String get staff_onboarding_sales_body =>
      'Create a customer order, invoice it and record the payment in one flow.';

  @override
  String get staff_onboarding_inventory_title => 'Stock that matches the shelf';

  @override
  String get staff_onboarding_inventory_body =>
      'Check availability, record movements and prepare production runs from the same list.';

  @override
  String get staff_action_go_home => 'Go to Home';

  @override
  String get staff_module_home => 'Home';

  @override
  String get staff_module_sales => 'Sales';

  @override
  String get staff_module_inventory => 'Inventory';

  @override
  String get staff_module_production => 'Production';

  @override
  String get staff_module_procurement => 'Procurement';

  @override
  String get staff_module_hr => 'HR';

  @override
  String get staff_module_finance => 'Finance';

  @override
  String get staff_module_admin => 'Admin';

  @override
  String get staff_module_more => 'More';

  @override
  String get staff_modules_title => 'Your modules';

  @override
  String get staff_modules_empty =>
      'No modules are enabled for this account yet. Ask an administrator for access.';

  @override
  String staff_module_placeholder_body(String module) {
    return 'The $module module is connected to the permission registry. Its screens arrive in a later task.';
  }

  @override
  String get staff_more_title => 'More';

  @override
  String get staff_more_settings => 'Settings';

  @override
  String get staff_more_account => 'Account';

  @override
  String get staff_sign_out => 'Sign out';

  @override
  String get staff_sign_out_confirm_title => 'Sign out?';

  @override
  String get staff_sign_out_confirm_body => 'You will need a new email code to sign in again.';

  @override
  String get staff_not_allowed_title => 'Access needed';

  @override
  String staff_not_allowed_body(String module) {
    return 'Your account does not have permission to open $module. Ask an administrator for access.';
  }

  @override
  String get staff_not_allowed_retry => 'Check again';

  @override
  String get staff_only_title => 'Staff account required';

  @override
  String get staff_only_body =>
      'This is a customer account. Use the Bkdash customer app, or sign in with a staff account.';

  @override
  String get staff_login_title => 'Staff sign in';

  @override
  String get staff_login_intro => 'Use your work email. We will send you a sign-in code.';

  @override
  String get staff_home_open_module => 'Open a module';

  @override
  String staff_more_role(String role) {
    return 'Signed in as $role';
  }

  @override
  String get staff_role_admin => 'Administrator';

  @override
  String get staff_role_staff => 'Staff';

  @override
  String get staff_role_customer => 'Customer';

  @override
  String staff_permission_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
      zero: 'No permissions',
    );
    return '$_temp0';
  }

  @override
  String get document_processing => 'The document is processing…';

  @override
  String get document_processingCapped =>
      'Still processing; the status check continues in the background.';

  @override
  String get document_processingFailed => 'Could not check the document status.';

  @override
  String get document_actionCheckNow => 'Check now';

  @override
  String get document_actionsDisabled =>
      'Actions are unavailable while the document is processing.';

  @override
  String get document_lines => 'Lines';

  @override
  String get document_addLine => 'Add line';

  @override
  String get document_noLines => 'No lines yet';

  @override
  String get document_totals => 'Totals';

  @override
  String get document_timelineDone => 'Done';

  @override
  String get document_timelineCurrent => 'Current';

  @override
  String get document_timelinePending => 'Pending';

  @override
  String get document_conflictTitle => 'The document changed';

  @override
  String get document_conflictBody =>
      'Someone else saved this document before you. Reload to see the server version, then re-apply the edits that still apply.';

  @override
  String get document_conflictChangedBy => 'Changed by';

  @override
  String get document_conflictVersion => 'Server version';

  @override
  String get document_conflictReapply => 'Reload and keep my edits';

  @override
  String get document_conflictReload => 'Reload';

  @override
  String get document_conflictKeepEditing => 'Keep editing';

  @override
  String get document_conflictLocalEdits => 'Edits that can be re-applied';

  @override
  String get document_conflictDroppedEdits => 'Edits that no longer apply';

  @override
  String get document_moneySection => 'Currency and exchange rate';

  @override
  String get document_rate => 'Exchange rate';

  @override
  String get document_rateLocked => 'The exchange rate is set by the server.';

  @override
  String get document_baseEquivalent => 'Base equivalent';

  @override
  String get document_deviationWarning =>
      'The rate differs from the official rate. Check the amount before confirming.';

  @override
  String get document_pendingTitle => 'Pending submissions';

  @override
  String get document_pendingEmpty => 'No pending submissions.';

  @override
  String get document_pendingCheck => 'Check status';

  @override
  String get document_pendingRetry => 'Retry with same key';

  @override
  String get document_pendingDiscard => 'Discard';

  @override
  String get document_pendingDiscardBlocked => 'Check the status before discarding.';

  @override
  String get document_pendingCreated => 'Saved';

  @override
  String get document_pendingKey => 'Key';

  @override
  String get document_pendingVerified => 'Verified';

  @override
  String get document_pendingUnverified => 'Awaiting verification';

  @override
  String get document_pendingChecking => 'Checking status…';

  @override
  String get document_lineItem => 'Item';

  @override
  String get document_lineChoose => 'Choose an item';

  @override
  String get document_lineSearch => 'Search items';

  @override
  String get document_lineNoResults => 'No matching items.';

  @override
  String get document_lineQuantity => 'Quantity';

  @override
  String get document_linePrice => 'Unit price';

  @override
  String get document_lineTotal => 'Line total';

  @override
  String get document_lineRemove => 'Remove line';

  @override
  String get document_lineQuantityInvalid => 'Quantity allows at most 3 decimal places.';

  @override
  String get document_linePriceInvalid => 'Enter a valid price.';

  @override
  String get document_lineRequired => 'Choose an item and enter a quantity and price.';

  @override
  String get document_currency => 'Currency';

  @override
  String get document_clearFilters => 'Clear filters';

  @override
  String get document_pendingCheckFailed => 'Could not check the status. Try again.';

  @override
  String get document_pendingRetryFailed =>
      'Could not retry the submission. Its key is still saved.';

  @override
  String get document_pendingDiscarded => 'Submission discarded.';

  @override
  String get staff_more_pendingSubtitle => 'Unresolved money postings';

  @override
  String get staff_more_documentKit => 'Document kit';

  @override
  String get document_kit_title => 'Document kit';

  @override
  String get document_kit_tabDocument => 'Document';

  @override
  String get document_kit_tabLists => 'Lists';

  @override
  String get document_kit_intro => 'A sample screen composing the document components.';

  @override
  String get document_kit_statusDraft => 'Draft';

  @override
  String get document_kit_statusConfirmed => 'Confirmed';

  @override
  String get document_kit_finish => 'Finish processing';

  @override
  String get document_kit_customer => 'Customer';

  @override
  String get document_kit_customerName => 'Al Noor Trading';

  @override
  String get document_kit_itemCement => 'Cement 50 kg';

  @override
  String get document_kit_itemSteel => 'Steel bars 10 mm';

  @override
  String get document_kit_confirm => 'Confirm document';

  @override
  String get document_kit_confirmed => 'Confirmed';

  @override
  String get document_kit_timeout =>
      'The server did not answer. The key is kept, so Retry is safe.';

  @override
  String get document_kit_showConflict => 'Show version conflict';

  @override
  String get document_kit_void => 'Void draft';

  @override
  String get document_kit_voidReason => 'Why is this draft being voided?';

  @override
  String get document_kit_voided => 'Draft voided.';

  @override
  String get document_kit_recent => 'Recent documents';

  @override
  String get document_kit_search => 'Search documents';

  @override
  String get document_kit_pendingSample => 'Confirm INV-2026-000123';

  @override
  String get document_kit_pendingSubtitle => 'A confirm that timed out';

  @override
  String get document_kit_total => 'Total';

  @override
  String get payments_title => 'Receipts';

  @override
  String get payments_empty => 'No receipts';

  @override
  String get payments_emptyBody => 'Recorded payments appear here.';

  @override
  String get payments_new => 'Record a payment';

  @override
  String get payments_customer => 'Customer';

  @override
  String get payments_customerHint => 'Search by name or code';

  @override
  String get payments_noCustomer => 'No customer matched';

  @override
  String get payments_method => 'Method';

  @override
  String get payments_methodCash => 'Cash';

  @override
  String get payments_methodBankTransfer => 'Bank transfer';

  @override
  String get payments_methodOther => 'Other';

  @override
  String get payments_tenderTitle => 'Tender';

  @override
  String get payments_tenderCurrency => 'Tender currency';

  @override
  String get payments_tenderAmount => 'Tender amount';

  @override
  String get payments_settleCurrency => 'Settlement currency';

  @override
  String get payments_settleAmount => 'Settlement amount';

  @override
  String get payments_settleAmountHint => 'Leave empty to settle the tender amount';

  @override
  String get payments_rate => 'Exchange rate';

  @override
  String get payments_rateHint => 'Base units for one unit of the settlement currency';

  @override
  String get payments_allocation => 'Allocation';

  @override
  String get payments_allocationAuto => 'Automatic';

  @override
  String get payments_allocationManual => 'Choose the invoices';

  @override
  String get payments_allocationAutoHint => 'The server settles the oldest open invoices first.';

  @override
  String get payments_invoices => 'Open invoices';

  @override
  String get payments_noInvoices => 'No open invoice for this customer';

  @override
  String get payments_allocateHint => 'Amount to apply to this invoice';

  @override
  String get payments_preview => 'Preview';

  @override
  String get payments_previewTender => 'Tender';

  @override
  String get payments_previewSettle => 'Settlement';

  @override
  String get payments_previewRate => 'Rate';

  @override
  String get payments_previewUnallocated => 'Unallocated';

  @override
  String get payments_record => 'Record the payment';

  @override
  String get payments_recorded => 'Receipt recorded';

  @override
  String get payments_amountInvalid => 'Enter a valid amount';

  @override
  String get payments_rateInvalid => 'Enter a valid rate';

  @override
  String get payments_detailTitle => 'Receipt';

  @override
  String get payments_statusConfirmed => 'Confirmed';

  @override
  String get payments_statusVoided => 'Voided';

  @override
  String get payments_receiptNo => 'Receipt number';

  @override
  String get payments_date => 'Date';

  @override
  String get payments_baseAmount => 'Amount in base currency';

  @override
  String get payments_unallocated => 'Unallocated';

  @override
  String get payments_allocations => 'Allocations';

  @override
  String payments_allocationTo(String invoiceNo) {
    return 'Invoice $invoiceNo';
  }

  @override
  String get payments_openInvoice => 'Open the invoice';

  @override
  String get payments_receivedBy => 'Received by';

  @override
  String get payments_reference => 'Reference';

  @override
  String get payments_note => 'Note';

  @override
  String get payments_void => 'Void the receipt';

  @override
  String get payments_voidBody =>
      'Voiding reverses the receipt and frees its invoices. The reason is kept.';

  @override
  String get payments_voidConsequences => 'Consequences';

  @override
  String get payments_voidConsequenceReversal => 'A reversing entry returns the money.';

  @override
  String get payments_voidConsequenceInvoices => 'The invoices become open again.';

  @override
  String get payments_voided => 'Receipt voided';

  @override
  String get payments_voidNotAllowed => 'This receipt cannot be voided.';

  @override
  String get payments_shareReceipt => 'Share the receipt';

  @override
  String get payments_amount => 'Amount';

  @override
  String get payments_currency => 'Currency';

  @override
  String get cashSale_title => 'Cash sale';

  @override
  String get cashSale_scanHint => 'Scan or search an item';

  @override
  String get cashSale_add => 'Add';

  @override
  String get cashSale_itemNotFound => 'No item matched';

  @override
  String get cashSale_items => 'Items';

  @override
  String get cashSale_emptyItems => 'Add at least one item.';

  @override
  String get cashSale_quantity => 'Quantity';

  @override
  String get cashSale_remove => 'Remove';

  @override
  String get cashSale_total => 'Total';

  @override
  String get cashSale_totalBase => 'Total in base currency';

  @override
  String get cashSale_currency => 'Sale currency';

  @override
  String get cashSale_rate => 'Exchange rate';

  @override
  String get cashSale_tenderCurrency => 'Paid in';

  @override
  String get cashSale_tenderAmount => 'Amount received';

  @override
  String get cashSale_change => 'Change';

  @override
  String get cashSale_changeShort => 'The amount is less than the total.';

  @override
  String get cashSale_confirm => 'Post the sale';

  @override
  String get cashSale_posted => 'Sale posted';

  @override
  String get cashSale_newSale => 'New sale';

  @override
  String get cashSale_receipt => 'Receipt';

  @override
  String get cashSale_customer => 'Customer';

  @override
  String get cashSale_customerRequired => 'Choose a customer';

  @override
  String get cashSale_quantityInvalid => 'Enter a valid quantity';

  @override
  String get returns_title => 'Returns';

  @override
  String get returns_empty => 'No returns';

  @override
  String get returns_emptyBody => 'Create a return from an invoice.';

  @override
  String get returns_new => 'New return';

  @override
  String get returns_invoice => 'Invoice';

  @override
  String get returns_invoiceHint => 'Search an invoice by number';

  @override
  String get returns_noInvoice => 'No invoice matched';

  @override
  String get returns_customer => 'Customer';

  @override
  String get returns_reason => 'Reason';

  @override
  String get returns_reasonRequired => 'Write the reason for the return';

  @override
  String get returns_lines => 'Lines to return';

  @override
  String get returns_quantity => 'Quantity';

  @override
  String returns_remaining(String qty) {
    return 'Returnable: $qty';
  }

  @override
  String get returns_condition => 'Condition';

  @override
  String get returns_conditionRestock => 'Back to stock';

  @override
  String get returns_conditionScrap => 'Scrap';

  @override
  String get returns_create => 'Create the return';

  @override
  String get returns_created => 'Return created';

  @override
  String get returns_statusDraft => 'Draft';

  @override
  String get returns_statusConfirmed => 'Confirmed';

  @override
  String get returns_statusCancelled => 'Cancelled';

  @override
  String get returns_inventoryNotRequired => 'No restock needed';

  @override
  String get returns_inventoryPending => 'Restock pending';

  @override
  String get returns_inventoryApplied => 'Restocked';

  @override
  String get returns_inventoryFailed => 'Restock failed';

  @override
  String get returns_inventoryFailedBody =>
      'The inventory service refused the restock. Retry when it answers.';

  @override
  String get returns_retry => 'Retry the restock';

  @override
  String get returns_retryHint => 'The same key is reused, so a retry cannot restock twice.';

  @override
  String get returns_retried => 'Restock retried';

  @override
  String get returns_detailTitle => 'Return';

  @override
  String get returns_date => 'Date';

  @override
  String get returns_total => 'Total';

  @override
  String get returns_totalBase => 'Total in base currency';

  @override
  String get returns_openInvoice => 'Open the invoice';

  @override
  String get returns_noLines => 'Choose at least one line';

  @override
  String get returns_quantityInvalid => 'Enter a valid quantity';

  @override
  String get returns_currency => 'Currency';

  @override
  String get receipt_title => 'Receipt';

  @override
  String get receipt_share => 'Share the PDF';

  @override
  String get receipt_saved => 'The PDF is saved and its path is copied.';

  @override
  String get receipt_failed => 'Could not create the PDF';

  @override
  String get receipt_preview => 'Preview';

  @override
  String get receipt_number => 'Number';

  @override
  String get receipt_date => 'Date';

  @override
  String get receipt_customer => 'Customer';

  @override
  String get receipt_amount => 'Amount';

  @override
  String get receipt_total => 'Total';

  @override
  String get receipt_preparedBy => 'Prepared by';

  @override
  String get receipt_paymentTitle => 'Payment receipt';

  @override
  String get receipt_cashSaleTitle => 'Cash sale receipt';

  @override
  String get receipt_statementTitle => 'Account statement';

  @override
  String get receipt_statementPeriod => 'Period';

  @override
  String get receipt_opening => 'Opening balance';

  @override
  String get receipt_closing => 'Closing balance';

  @override
  String get receipt_footer => 'Generated by the staff app';

  @override
  String get receipt_lineItem => 'Item';

  @override
  String get receipt_lineQuantity => 'Quantity';

  @override
  String get receipt_lineAmount => 'Amount';

  @override
  String get cashSale_noPrice => 'No price for this item in the sale currency.';

  @override
  String get payments_voidReason => 'Reason for the void';

  @override
  String get cart_title => 'Cart';

  @override
  String get cart_emptyTitle => 'Your cart is empty';

  @override
  String get cart_emptyBody => 'Add items from the price list to start an order.';

  @override
  String get cart_browseCatalogue => 'Browse the price list';

  @override
  String get cart_subtotal => 'Estimated subtotal';

  @override
  String get cart_estimateNote =>
      'This is an estimate. The factory confirms the final price when it accepts the order.';

  @override
  String get cart_checkout => 'Continue to checkout';

  @override
  String get cart_cartFull => 'The cart is full (at most 100 lines).';

  @override
  String get cart_quantity => 'Quantity';

  @override
  String get cart_unitPrice => 'Unit price';

  @override
  String get cart_lineTotal => 'Line total';

  @override
  String get cart_remove => 'Remove';

  @override
  String get cart_unavailable => 'This item is no longer in the price list.';

  @override
  String get cart_outOfStock => 'No stock is available now.';

  @override
  String get cart_exceedsStock => 'The quantity exceeds the available stock.';

  @override
  String get cart_unavailableHint => 'Review these lines before you submit.';

  @override
  String get cart_checkingPrices => 'Checking the prices…';

  @override
  String get cart_checkFailed =>
      'Could not check the prices. These are the last prices that arrived.';

  @override
  String get cart_viewCart => 'View the cart';

  @override
  String get cart_quantityInvalid => 'Enter a valid quantity.';

  @override
  String get cart_noLinesInCurrency => 'No items in this currency.';

  @override
  String get cart_openCart => 'Open the cart';

  @override
  String cart_lineCount(int count) {
    return '$count lines';
  }

  @override
  String get checkout_title => 'Checkout';

  @override
  String get checkout_reviewTitle => 'Review the order';

  @override
  String get checkout_method => 'Pickup or delivery';

  @override
  String get checkout_pickup => 'Pick up at the factory';

  @override
  String get checkout_delivery => 'Delivery';

  @override
  String get checkout_address => 'Delivery address';

  @override
  String get checkout_contactName => 'Contact name';

  @override
  String get checkout_contactPhone => 'Contact phone';

  @override
  String get checkout_requestedDate => 'Requested date';

  @override
  String get checkout_dateHint => 'In the factory time zone. You cannot choose a past day.';

  @override
  String get checkout_note => 'Note';

  @override
  String get checkout_noteHint => 'Optional instructions for the factory';

  @override
  String get checkout_continue => 'Review';

  @override
  String get checkout_back => 'Edit';

  @override
  String get checkout_submit => 'Submit the order';

  @override
  String get checkout_estimateNote =>
      'The totals are estimates. The factory sets the final price when it accepts the order.';

  @override
  String get checkout_deliveryFeeNote => 'The delivery fee is set by the factory.';

  @override
  String get checkout_required => 'This field is required.';

  @override
  String get checkout_phoneInvalid => 'Enter a valid international number, such as +963…';

  @override
  String get checkout_dateInPast => 'Choose today or a later day.';

  @override
  String get checkout_tooLong => 'The text is too long.';

  @override
  String get checkout_currency => 'Currency';

  @override
  String get checkout_errorInactive => 'Your account cannot place orders now.';

  @override
  String get checkout_errorItemChanged =>
      'The price list changed. Review the cart, then try again.';

  @override
  String get checkout_errorInProgress => 'Your previous request is still running. Wait a moment.';

  @override
  String get checkout_placed => 'The order was sent.';

  @override
  String get checkout_kept => 'Your cart is unchanged.';

  @override
  String get orders_allStatuses => 'All';

  @override
  String get orders_refreshFailed => 'Could not refresh.';

  @override
  String get orderDetail_title => 'Order';

  @override
  String get orderDetail_notFoundTitle => 'Order not found';

  @override
  String get orderDetail_notFoundBody =>
      'The link may be old, or the order is not on your account.';

  @override
  String get orderDetail_timeline => 'Timeline';

  @override
  String get orderDetail_rejectReason => 'Reason for rejection';

  @override
  String get orderDetail_reservation => 'Stock';

  @override
  String get orderDetail_reservationPending => 'Checking stock…';

  @override
  String get orderDetail_reservationApplied => 'Stock reserved.';

  @override
  String get orderDetail_reservationFailed => 'We will contact you about availability.';

  @override
  String get orderDetail_reservationNotRequired => 'No stock check is needed.';

  @override
  String get orderDetail_deliveryTo => 'Deliver to';

  @override
  String get orderDetail_pickupAt => 'Pick up at the factory';

  @override
  String get orderDetail_note => 'Your note';

  @override
  String get orderDetail_placedAt => 'Order date';

  @override
  String get orderDetail_requestedFor => 'Requested for';

  @override
  String get orderDetail_timelineRequested => 'Sent';

  @override
  String get orderDetail_timelineConfirmed => 'Confirmed';

  @override
  String get orderDetail_timelinePartiallyInvoiced => 'Partly invoiced';

  @override
  String get orderDetail_timelineInvoiced => 'Invoiced';

  @override
  String get orderDetail_timelineRejected => 'Rejected';

  @override
  String get orderDetail_timelineCancelled => 'Cancelled';

  @override
  String orderDetail_updatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String cart_priceChanged(String from, String to) {
    return 'The price changed from $from to $to.';
  }

  @override
  String get checkout_totals => 'Totals';

  @override
  String get businessDate => 'Business date';

  @override
  String get common_actionAdd => 'Add';

  @override
  String get common_actionClose => 'Close';

  @override
  String get common_actionContinue => 'Continue';

  @override
  String get common_actionEdit => 'Edit';

  @override
  String get common_actionRemove => 'Remove';

  @override
  String get common_actionSave => 'Save';

  @override
  String get common_more => 'More';

  @override
  String get inventory_title => 'Inventory';

  @override
  String get inventory_searchHint => 'Search by name or SKU';

  @override
  String get inventory_itemsEmpty => 'No items';

  @override
  String get inventory_itemsEmptyBody => 'Change the search or the filters, or create an item.';

  @override
  String get inventory_itemTitle => 'Item';

  @override
  String get inventory_itemNew => 'New item';

  @override
  String get inventory_itemCreate => 'Create the item';

  @override
  String get inventory_itemCreated => 'Item created';

  @override
  String get inventory_itemEdit => 'Edit item';

  @override
  String get inventory_itemSaved => 'Item saved';

  @override
  String get inventory_itemArchived => 'Item archived';

  @override
  String get inventory_itemArchive => 'Archive the item';

  @override
  String get inventory_itemArchiveBody =>
      'The item leaves every picker. Its history stays in the ledger.';

  @override
  String inventory_itemArchiveConfirm(String name) {
    return 'Archive $name?';
  }

  @override
  String get inventory_itemConflict => 'This item changed on the server. Reload it and try again.';

  @override
  String get inventory_itemType => 'Item type';

  @override
  String get inventory_typeRawMaterial => 'Raw material';

  @override
  String get inventory_typeConsumable => 'Consumable';

  @override
  String get inventory_typeFinishedGood => 'Finished good';

  @override
  String get inventory_typeTradedGood => 'Traded good';

  @override
  String get inventory_sku => 'SKU';

  @override
  String get inventory_skuHint => 'Letters, digits, dot, dash or underscore';

  @override
  String get inventory_skuInvalid => '1 to 40 letters, digits, dot, dash or underscore';

  @override
  String get inventory_name => 'Name';

  @override
  String get inventory_nameEn => 'Name (English)';

  @override
  String get inventory_nameRequired => 'The name is required.';

  @override
  String get inventory_barcode => 'Barcode';

  @override
  String get inventory_barcodeHint => 'Scan or type the barcode';

  @override
  String get inventory_barcodeEditHint => 'Leave it empty to keep the current barcode.';

  @override
  String get inventory_barcodeDuplicate => 'This barcode is already used by another item.';

  @override
  String get inventory_groupCode => 'Group code';

  @override
  String get inventory_description => 'Description';

  @override
  String get inventory_image => 'Image';

  @override
  String get inventory_imageChoose => 'Choose image';

  @override
  String get inventory_imageChange => 'Change image';

  @override
  String get inventory_imageRemove => 'Remove image';

  @override
  String get inventory_imageHint => 'JPEG, PNG or WebP, up to 5 MiB.';

  @override
  String get inventory_imageInvalidType => 'Choose a JPEG, PNG or WebP image.';

  @override
  String get inventory_imageTooLarge => 'The image is larger than 5 MiB.';

  @override
  String get inventory_imageRequired => 'Choose an image for the item.';

  @override
  String get inventory_minStockLevel => 'Minimum stock';

  @override
  String get inventory_unit => 'Unit';

  @override
  String get inventory_unitRequired => 'Choose a unit.';

  @override
  String get inventory_unitsUnavailable => 'Units are unavailable. Check your permission.';

  @override
  String get inventory_unitsForTypeEmpty =>
      'No units are set for this item type. Ask an administrator.';

  @override
  String get inventory_unitsTitle => 'Units';

  @override
  String get inventory_unitsNote =>
      'Units show for the item types selected here. Admins can add or edit a unit.';

  @override
  String get inventory_unitNew => 'New unit';

  @override
  String get inventory_unitEdit => 'Edit unit';

  @override
  String get inventory_unitCreated => 'Unit created';

  @override
  String get inventory_unitUpdated => 'Unit updated';

  @override
  String get inventory_unitCode => 'Unit code';

  @override
  String get inventory_unitName => 'Unit name';

  @override
  String get inventory_unitCodeHint => '1 to 10 letters, digits, dot, dash or underscore';

  @override
  String get inventory_unitCodeInvalid => 'Enter 1 to 10 letters, digits, dot, dash or underscore.';

  @override
  String get inventory_unitKind => 'Unit kind';

  @override
  String get inventory_unitKindWeight => 'Weight';

  @override
  String get inventory_unitKindVolume => 'Volume';

  @override
  String get inventory_unitKindCount => 'Count';

  @override
  String get inventory_unitKindLength => 'Length';

  @override
  String get inventory_itemTypes => 'Item types';

  @override
  String get inventory_itemTypeAll => 'All item types';

  @override
  String get inventory_unitItemTypesHint =>
      'Leave all unselected to show this unit for every item type.';

  @override
  String get inventory_category => 'Category';

  @override
  String get inventory_categoryNone => 'No category';

  @override
  String get inventory_categoryName => 'Category name';

  @override
  String get inventory_categoryNew => 'New category';

  @override
  String get inventory_categoryCreated => 'Category created';

  @override
  String get inventory_categoryUpdated => 'Category updated';

  @override
  String get inventory_categoryDeleted => 'Category deleted';

  @override
  String get inventory_categoryEdit => 'Edit category';

  @override
  String get inventory_categoryDelete => 'Delete category';

  @override
  String inventory_categoryDeleteConfirm(String name) {
    return 'Delete $name? Items that still use it refuse the delete.';
  }

  @override
  String get inventory_categoriesTitle => 'Categories';

  @override
  String get inventory_categoriesEmpty => 'No categories';

  @override
  String get inventory_categoriesNote =>
      'Categories carry an item type, tank sizes and a picture. Admins can add, edit or delete a category.';

  @override
  String get inventory_categoryItemTypeHint =>
      'This category shows only for the selected item type. Choose all item types to show it for every type.';

  @override
  String get inventory_categoriesForTypeEmpty =>
      'No categories are set for this item type. Ask an administrator.';

  @override
  String get inventory_categorySizes => 'Sizes in liters';

  @override
  String get inventory_categorySizesHint =>
      'Positive whole numbers in liters, separated by commas, e.g. 500, 1000';

  @override
  String get inventory_categorySizesInvalid =>
      'Enter positive whole numbers in liters, separated by commas.';

  @override
  String get inventory_sortOrder => 'Sort order';

  @override
  String get inventory_sortOrderInvalid => 'Enter a whole number between -1000 and 1000.';

  @override
  String inventory_tankSize(int liters, String barrels) {
    return '$liters liters ($barrels barrels)';
  }

  @override
  String inventory_tankSizeOne(int liters, String barrels) {
    return '$liters liters ($barrels barrel)';
  }

  @override
  String get inventory_tankSpec => 'Tank specification';

  @override
  String get inventory_tankShape => 'Tank shape';

  @override
  String get inventory_shapeVerticalCylinder => 'Vertical cylinder';

  @override
  String get inventory_shapeHorizontalCylinder => 'Horizontal cylinder';

  @override
  String get inventory_shapeRectangular => 'Rectangular';

  @override
  String get inventory_shapeConical => 'Conical';

  @override
  String get inventory_shapeOther => 'Other';

  @override
  String get inventory_tankColor => 'Color';

  @override
  String get inventory_tankColorRequired => 'Choose the tank color.';

  @override
  String get inventory_colorRed => 'Red';

  @override
  String get inventory_colorWhite => 'White';

  @override
  String get inventory_colorBlack => 'Black';

  @override
  String get inventory_colorGray => 'Gray';

  @override
  String get inventory_tankCapacity => 'Capacity in liters';

  @override
  String get inventory_tankCapacityHint => 'Choose a size from the selected category.';

  @override
  String get inventory_tankCapacityRequired => 'Choose the capacity in liters.';

  @override
  String get inventory_tankCapacitySelect => 'Choose a size';

  @override
  String get inventory_tankCapacityNeedCategory => 'Choose a category first.';

  @override
  String get inventory_litersUnit => 'L';

  @override
  String get inventory_quantity => 'Quantity';

  @override
  String get inventory_quantityInvalid => 'A number with up to three decimals';

  @override
  String get inventory_onHand => 'On hand';

  @override
  String get inventory_reserved => 'Reserved';

  @override
  String get inventory_available => 'Available';

  @override
  String get inventory_itemOpenFromList =>
      'Open the item from the inventory list to see and edit all of it.';

  @override
  String get inventory_lowStockOnly => 'Low stock only';

  @override
  String get inventory_lowStock => 'Low stock';

  @override
  String get inventory_avgCost => 'Average cost';

  @override
  String get inventory_stockValue => 'Stock value';

  @override
  String get inventory_value => 'Value';

  @override
  String inventory_lastMovement(String date) {
    return 'Last movement: $date';
  }

  @override
  String get inventory_balancesTitle => 'Stock balances';

  @override
  String get inventory_balancesEmpty => 'No balances';

  @override
  String get inventory_balancesEmptyBody => 'Change the filter, or read the items list.';

  @override
  String get inventory_ledgerTitle => 'Stock ledger';

  @override
  String get inventory_ledgerForItem => 'Open the ledger of this item';

  @override
  String get inventory_ledgerEmpty => 'No movements';

  @override
  String get inventory_ledgerEmptyBody => 'Change the filters or the date window.';

  @override
  String get inventory_balanceAfter => 'Balance after';

  @override
  String get inventory_oneItem => 'One item';

  @override
  String get inventory_anyDate => 'Any date';

  @override
  String get inventory_movementOpening => 'Opening';

  @override
  String get inventory_movementPurchase => 'Purchase';

  @override
  String get inventory_movementProductionConsume => 'Production use';

  @override
  String get inventory_movementProductionOutput => 'Production output';

  @override
  String get inventory_movementFuel => 'Fuel';

  @override
  String get inventory_movementSale => 'Sale';

  @override
  String get inventory_movementSaleReturn => 'Sale return';

  @override
  String get inventory_movementAdjustment => 'Adjustment';

  @override
  String get inventory_availabilityTitle => 'Availability check';

  @override
  String get inventory_availabilityLines => 'Items to check';

  @override
  String get inventory_availabilityEmpty => 'No items yet';

  @override
  String get inventory_availabilityEmptyBody =>
      'Scan a barcode or search a name to add the first item.';

  @override
  String get inventory_availabilityCheck => 'Check availability';

  @override
  String get inventory_availabilityResult => 'Result';

  @override
  String get inventory_availabilitySufficient => 'All available';

  @override
  String get inventory_availabilityShort => 'Some items are short';

  @override
  String get inventory_requested => 'Requested';

  @override
  String get inventory_shortage => 'Short by';

  @override
  String get inventory_scanHint => 'Scan or search an item';

  @override
  String inventory_scanUnknown(String term) {
    return 'Nothing matches \"$term\".';
  }

  @override
  String get inventory_scanUnknownTitle => 'Unknown barcode';

  @override
  String get inventory_scanNoStock => 'This item has no stock record yet.';

  @override
  String get inventory_stocktakeTitle => 'Stocktake';

  @override
  String get inventory_stocktakeNew => 'New stocktake';

  @override
  String get inventory_stocktakeSaveDraft => 'Save draft';

  @override
  String inventory_stocktakeSaved(String docNo) {
    return 'Draft $docNo saved';
  }

  @override
  String get inventory_stocktakeConfirm => 'Confirm the count';

  @override
  String get inventory_stocktakeConfirmTitle => 'Review the count';

  @override
  String get inventory_stocktakeConfirmBody =>
      'Confirming writes the count to the ledger and cannot be undone.';

  @override
  String get inventory_stocktakeConfirmFinalTitle => 'Apply this count?';

  @override
  String get inventory_stocktakeConfirmFinalBody =>
      'The quantities change now. This cannot be undone.';

  @override
  String inventory_stocktakeConfirmFinalBodyFor(int lines, String increase) {
    return '$lines lines change, $increase added in total. This cannot be undone.';
  }

  @override
  String inventory_stocktakeConfirmed(String docNo) {
    return 'Count $docNo applied';
  }

  @override
  String get inventory_stocktakeCancelDraft => 'Cancel the draft';

  @override
  String get inventory_stocktakeCancelBody =>
      'The draft is cancelled and kept for the record. Write why.';

  @override
  String inventory_stocktakeCancelled(String docNo) {
    return 'Document $docNo cancelled';
  }

  @override
  String get inventory_stocktakeDiscard => 'Discard the local count';

  @override
  String get inventory_stocktakeDiscardBody =>
      'The counts on this device are removed. A saved draft stays on the server.';

  @override
  String get inventory_stocktakeResumed => 'A count was resumed from this device.';

  @override
  String get inventory_stocktakeEmpty => 'Nothing counted yet';

  @override
  String get inventory_stocktakeEmptyBody => 'Scan an item to add the first line.';

  @override
  String get inventory_systemQty => 'System quantity';

  @override
  String get inventory_countedQty => 'Counted';

  @override
  String get inventory_difference => 'Difference';

  @override
  String get inventory_notCounted => 'Not counted';

  @override
  String get inventory_lineNote => 'Line note';

  @override
  String get inventory_reason => 'Reason';

  @override
  String get inventory_cancelReason => 'Cancel reason';

  @override
  String inventory_increases(int count) {
    return '$count increases';
  }

  @override
  String inventory_decreases(int count) {
    return '$count decreases';
  }

  @override
  String get inventory_draftVersion => 'Draft version';

  @override
  String get inventory_adjustmentsTitle => 'Stock adjustments';

  @override
  String get inventory_adjustmentsEmpty => 'No adjustments';

  @override
  String get inventory_adjustmentsEmptyBody => 'Start a stocktake to count items.';

  @override
  String get inventory_adjustmentTitle => 'Adjustment';

  @override
  String get inventory_adjustmentType => 'Kind';

  @override
  String get inventory_adjustmentTypeOpening => 'Opening count';

  @override
  String get inventory_adjustmentTypeStocktake => 'Stocktake';

  @override
  String get inventory_adjustmentTypeManual => 'Manual';

  @override
  String get inventory_adjustmentStatusDraft => 'Draft';

  @override
  String get inventory_adjustmentStatusConfirmed => 'Confirmed';

  @override
  String get inventory_adjustmentStatusCancelled => 'Cancelled';

  @override
  String get inventory_adjustmentLines => 'Lines';

  @override
  String inventory_adjustmentLineCount(int count) {
    return '$count lines';
  }

  @override
  String get procurement_title => 'Procurement';

  @override
  String get procurement_suppliers => 'Suppliers';

  @override
  String get suppliers_title => 'Supplier';

  @override
  String get suppliers_searchHint => 'Search suppliers';

  @override
  String get suppliers_empty => 'No suppliers yet';

  @override
  String get suppliers_emptyBody => 'Add the first supplier to start buying.';

  @override
  String get suppliers_new => 'New supplier';

  @override
  String get suppliers_edit => 'Edit supplier';

  @override
  String get suppliers_code => 'Code';

  @override
  String get suppliers_name => 'Name';

  @override
  String get suppliers_contact => 'Contact';

  @override
  String get suppliers_phone => 'Phone';

  @override
  String get suppliers_email => 'E-mail';

  @override
  String get suppliers_address => 'Address';

  @override
  String get suppliers_taxNumber => 'Tax number';

  @override
  String get suppliers_defaultCurrency => 'Default currency';

  @override
  String get suppliers_defaultCurrencyNone => 'No default currency';

  @override
  String get suppliers_paymentTerms => 'Payment terms in days';

  @override
  String get suppliers_notes => 'Notes';

  @override
  String get suppliers_save => 'Save';

  @override
  String get suppliers_cancel => 'Cancel';

  @override
  String get suppliers_confirm => 'Confirm';

  @override
  String get suppliers_created => 'The supplier was created.';

  @override
  String get suppliers_updated => 'The supplier was updated.';

  @override
  String get suppliers_fieldRequired => 'This field is required.';

  @override
  String get suppliers_fieldCode => 'Use 1 to 20 letters, digits, dot, dash or underscore.';

  @override
  String get suppliers_fieldPhone => 'This is not a phone number.';

  @override
  String get suppliers_fieldEmail => 'This is not an e-mail address.';

  @override
  String get suppliers_fieldTerms => 'Use 0 to 365 days.';

  @override
  String get suppliers_fieldAmount => 'Enter an amount with at most two decimals.';

  @override
  String get suppliers_active => 'Active';

  @override
  String get suppliers_inactive => 'Inactive';

  @override
  String get suppliers_deactivate => 'Deactivate';

  @override
  String get suppliers_deactivateTitle => 'Deactivate this supplier?';

  @override
  String get suppliers_deactivateBody =>
      'The record and its invoices stay. No new document can be raised for it.';

  @override
  String get suppliers_deactivated => 'The supplier was deactivated.';

  @override
  String get suppliers_statement => 'Statement';

  @override
  String get suppliers_statementTitle => 'Supplier statement';

  @override
  String get suppliers_statementEmpty => 'No entries in this currency.';

  @override
  String get suppliers_statementShareCsv => 'Share CSV';

  @override
  String get suppliers_statementCsvCopied => 'The CSV was copied.';

  @override
  String get suppliers_statementCsvFailed => 'The CSV could not be built.';

  @override
  String get suppliers_openingBalance => 'Opening balance';

  @override
  String get suppliers_openingBalanceBody =>
      'The amount is signed. A positive value is what we owe the supplier.';

  @override
  String get suppliers_openingBalanceSaved => 'The opening balance was recorded.';

  @override
  String get suppliers_openingBalanceExists =>
      'This supplier already has entries. Record the opening balance anyway?';

  @override
  String get suppliers_openingBalanceAlready =>
      'An opening balance already exists for this currency.';

  @override
  String get suppliers_amount => 'Amount';

  @override
  String get suppliers_date => 'Date';

  @override
  String get suppliers_note => 'Note';

  @override
  String get suppliers_currency => 'Currency';

  @override
  String get suppliers_opening => 'Balance before the entries';

  @override
  String get suppliers_closing => 'Balance after the entries';

  @override
  String get suppliers_entries => 'Entries';

  @override
  String get suppliers_entryOpeningBalance => 'Opening balance';

  @override
  String get suppliers_entryInvoice => 'Purchase invoice';

  @override
  String get suppliers_entryInvoiceCancel => 'Purchase invoice cancelled';

  @override
  String get suppliers_entryPayment => 'Supplier payment';

  @override
  String get suppliers_entryPaymentVoid => 'Payment voided';

  @override
  String get suppliers_entryAdjustment => 'Adjustment';

  @override
  String get procurement_invoices => 'Purchase invoices';

  @override
  String get purchase_title => 'Purchase invoice';

  @override
  String get purchase_new => 'New purchase invoice';

  @override
  String get purchase_edit => 'Edit invoice';

  @override
  String get purchase_empty => 'No purchase invoices yet';

  @override
  String get purchase_emptyBody => 'Start with a purchase invoice for an active supplier.';

  @override
  String get purchase_statusDraft => 'Draft';

  @override
  String get purchase_statusConfirmed => 'Confirmed';

  @override
  String get purchase_statusCancelled => 'Cancelled';

  @override
  String get purchase_inventoryNotRequired => 'Stock not required';

  @override
  String get purchase_inventoryPending => 'Stock pending';

  @override
  String get purchase_inventoryApplied => 'Stock applied';

  @override
  String get purchase_inventoryFailed => 'Stock failed';

  @override
  String get purchase_paymentUnpaid => 'Unpaid';

  @override
  String get purchase_paymentPartial => 'Part paid';

  @override
  String get purchase_paymentPaid => 'Paid';

  @override
  String get purchase_supplier => 'Supplier';

  @override
  String get purchase_supplierInvoiceNo => 'Supplier invoice number';

  @override
  String get purchase_date => 'Invoice date';

  @override
  String get purchase_dueDate => 'Due date';

  @override
  String get purchase_currency => 'Currency';

  @override
  String get purchase_fxRate => 'Exchange rate';

  @override
  String get purchase_tax => 'Tax';

  @override
  String get purchase_note => 'Note';

  @override
  String get purchase_lines => 'Lines';

  @override
  String get purchase_addLine => 'Add line';

  @override
  String get purchase_removeLine => 'Remove line';

  @override
  String get purchase_item => 'Item';

  @override
  String get purchase_quantity => 'Quantity';

  @override
  String get purchase_unitCost => 'Unit cost';

  @override
  String get purchase_lineTotal => 'Line total';

  @override
  String get purchase_subtotal => 'Subtotal';

  @override
  String get purchase_total => 'Total';

  @override
  String get purchase_totalBase => 'Total in the base currency';

  @override
  String get purchase_paid => 'Paid';

  @override
  String get purchase_save => 'Save draft';

  @override
  String get purchase_saved => 'The draft was saved.';

  @override
  String get purchase_confirm => 'Confirm invoice';

  @override
  String get purchase_confirmTitle => 'Confirm this invoice?';

  @override
  String get purchase_confirmBody =>
      'The invoice enters the supplier ledger. The stock is applied after that.';

  @override
  String get purchase_confirmed => 'The invoice was confirmed.';

  @override
  String get purchase_cancel => 'Cancel invoice';

  @override
  String get purchase_cancelTitle => 'Cancel this invoice?';

  @override
  String get purchase_cancelBody => 'The invoice is reversed in the supplier ledger.';

  @override
  String get purchase_cancelled => 'The invoice was cancelled.';

  @override
  String get purchase_retry => 'Retry the stock posting';

  @override
  String get purchase_retried => 'The stock posting was sent again.';

  @override
  String get purchase_stockError => 'Stock failure';

  @override
  String get purchase_needSupplier => 'Choose a supplier first.';

  @override
  String get purchase_needLines => 'Add at least one line with a valid quantity and cost.';

  @override
  String get purchase_fieldQuantity => 'Enter a quantity above zero.';

  @override
  String get purchase_fieldCost => 'Enter a valid amount.';

  @override
  String get purchase_fieldFx => 'Enter an exchange rate above zero.';

  @override
  String get purchase_pickItem => 'Search items';

  @override
  String get purchase_noItems => 'No matching item.';

  @override
  String get procurement_payments => 'Supplier payments';

  @override
  String get supplierPayments_title => 'Supplier payment';

  @override
  String get supplierPayments_new => 'New payment';

  @override
  String get supplierPayments_empty => 'No payments yet';

  @override
  String get supplierPayments_emptyBody => 'Record the first payment to a supplier.';

  @override
  String get supplierPayments_statusConfirmed => 'Confirmed';

  @override
  String get supplierPayments_statusVoided => 'Voided';

  @override
  String get supplierPayments_methodCash => 'Cash';

  @override
  String get supplierPayments_methodBankTransfer => 'Bank transfer';

  @override
  String get supplierPayments_methodOther => 'Other';

  @override
  String get supplierPayments_method => 'Method';

  @override
  String get supplierPayments_account => 'Account';

  @override
  String get supplierPayments_noAccount => 'No account can take the payment.';

  @override
  String get supplierPayments_tender => 'Amount handed over';

  @override
  String get supplierPayments_settle => 'Amount settled';

  @override
  String get supplierPayments_reference => 'Reference';

  @override
  String get supplierPayments_unallocated => 'Unallocated';

  @override
  String get supplierPayments_allocations => 'Allocations';

  @override
  String get supplierPayments_allocate => 'Allocate to invoices';

  @override
  String get supplierPayments_autoAllocate =>
      'The server settles the oldest invoices first. Any surplus stays a credit.';

  @override
  String get supplierPayments_save => 'Record payment';

  @override
  String get supplierPayments_saved => 'The payment was recorded.';

  @override
  String get supplierPayments_void => 'Void payment';

  @override
  String get supplierPayments_voidTitle => 'Void this payment?';

  @override
  String get supplierPayments_voidBody =>
      'The payment is reversed and its invoices become open again.';

  @override
  String get supplierPayments_voided => 'The payment was voided.';

  @override
  String get supplierPayments_needAmount => 'Enter an amount above zero.';

  @override
  String get supplierPayments_needAccount => 'Choose an account first.';

  @override
  String get supplierPayments_needSupplier => 'Choose a supplier first.';

  @override
  String get supplierPayments_date => 'Payment date';

  @override
  String get production_title => 'Production';

  @override
  String get production_equipment => 'Equipment';

  @override
  String get production_boms => 'Recipes';

  @override
  String get production_runs => 'Runs';

  @override
  String get production_fuel => 'Fuel';

  @override
  String get production_reports => 'Reports';

  @override
  String get production_pickItem => 'Choose an item';

  @override
  String get production_noItems => 'No item matches.';

  @override
  String get equipment_title => 'Equipment';

  @override
  String get equipment_searchHint => 'Search equipment';

  @override
  String get equipment_empty => 'No equipment yet';

  @override
  String get equipment_emptyBody => 'Add the first kiln or machine so runs can name it.';

  @override
  String get equipment_new => 'New equipment';

  @override
  String get equipment_edit => 'Edit equipment';

  @override
  String get equipment_code => 'Code';

  @override
  String get equipment_name => 'Name';

  @override
  String get equipment_type => 'Type';

  @override
  String get equipment_status => 'Status';

  @override
  String get equipment_defaultFuel => 'Default fuel item';

  @override
  String get equipment_noFuel => 'No fuel item';

  @override
  String get equipment_fuelSet => 'Fuel item set';

  @override
  String get equipment_clearFuel => 'Clear the fuel item';

  @override
  String get equipment_notes => 'Notes';

  @override
  String get equipment_save => 'Save';

  @override
  String get equipment_created => 'The equipment was added.';

  @override
  String get equipment_updated => 'The equipment was updated.';

  @override
  String get equipment_needCode => 'Enter a code.';

  @override
  String get equipment_needName => 'Enter a name.';

  @override
  String get equipment_fieldCode => 'Use 1 to 20 letters, digits, dot, dash or underscore.';

  @override
  String get equipment_showRetired => 'Show retired';

  @override
  String get equipment_typeMachine => 'Machine';

  @override
  String get equipment_typeGenerator => 'Generator';

  @override
  String get equipment_typeMold => 'Mold';

  @override
  String get equipment_typeVehicle => 'Vehicle';

  @override
  String get equipment_typeOther => 'Other';

  @override
  String get equipment_statusActive => 'Active';

  @override
  String get equipment_statusMaintenance => 'Maintenance';

  @override
  String get equipment_statusRetired => 'Retired';

  @override
  String get bom_title => 'Recipe';

  @override
  String get bom_empty => 'No recipes yet';

  @override
  String get bom_emptyBody => 'A recipe lists the materials one finished item needs.';

  @override
  String get bom_new => 'New recipe';

  @override
  String get bom_edit => 'Edit recipe';

  @override
  String get bom_finishedItem => 'Finished item';

  @override
  String get bom_needItem => 'Choose the finished item.';

  @override
  String get bom_name => 'Recipe name';

  @override
  String get bom_notes => 'Notes';

  @override
  String get bom_components => 'Components';

  @override
  String get bom_addComponent => 'Add component';

  @override
  String get bom_quantityPerUnit => 'Quantity per unit';

  @override
  String get bom_wastePercent => 'Waste %';

  @override
  String get bom_removeComponent => 'Remove component';

  @override
  String get bom_save => 'Save';

  @override
  String get bom_created => 'The recipe was created.';

  @override
  String get bom_updated => 'The recipe was updated.';

  @override
  String get bom_activated => 'The recipe is active.';

  @override
  String get bom_activate => 'Activate recipe';

  @override
  String get bom_activateTitle => 'Activate this recipe?';

  @override
  String get bom_activateBody =>
      'The active recipe of this item is archived. New runs use this recipe.';

  @override
  String get bom_needComponents => 'Add at least one component with a quantity above zero.';

  @override
  String get bom_duplicate => 'This component is already in the recipe.';

  @override
  String get bom_version => 'Version';

  @override
  String get bom_activatedAt => 'Activated';

  @override
  String get bom_cancel => 'Cancel';

  @override
  String get bom_confirm => 'Activate';

  @override
  String get bom_statusDraft => 'Draft';

  @override
  String get bom_statusActive => 'Active';

  @override
  String get bom_statusArchived => 'Archived';

  @override
  String get run_title => 'Run';

  @override
  String get run_new => 'Plan run';

  @override
  String get run_empty => 'No runs yet';

  @override
  String get run_emptyBody => 'Plan a run to consume a recipe\'s components.';

  @override
  String get run_needsResend => 'Needs resend';

  @override
  String get run_statusPlanned => 'Planned';

  @override
  String get run_statusInProgress => 'In progress';

  @override
  String get run_statusCompleted => 'Completed';

  @override
  String get run_statusCancelled => 'Cancelled';

  @override
  String get run_statusReversed => 'Reversed';

  @override
  String get run_inventory => 'Stock posting';

  @override
  String get run_inventoryNotRequired => 'No stock required';

  @override
  String get run_inventoryPending => 'Stock posting in progress';

  @override
  String get run_inventoryApplied => 'Stock posted';

  @override
  String get run_inventoryFailed => 'Stock posting failed';

  @override
  String get run_inventoryFailedTitle => 'The stock posting failed';

  @override
  String get run_bom => 'Recipe';

  @override
  String get run_pickBom => 'Choose an active recipe';

  @override
  String get run_selectBom => 'Choose an active recipe';

  @override
  String get run_noBoms => 'No active recipe yet. Activate one first.';

  @override
  String get run_goodQty => 'Good quantity';

  @override
  String get run_rejectQty => 'Rejected quantity';

  @override
  String get run_equipment => 'Equipment';

  @override
  String get run_pickEquipment => 'Choose equipment';

  @override
  String get run_shift => 'Shift';

  @override
  String get run_plannedDate => 'Planned date';

  @override
  String get run_businessDate => 'Business date';

  @override
  String get run_note => 'Note';

  @override
  String get run_planSave => 'Plan the run';

  @override
  String get run_needOutput => 'Choose a recipe and a quantity above zero.';

  @override
  String get run_planned => 'The run is planned.';

  @override
  String get run_outputs => 'Output';

  @override
  String get run_materials => 'Components';

  @override
  String get run_actual => 'Actual';

  @override
  String get run_variance => 'Variance';

  @override
  String get run_costs => 'Costs';

  @override
  String get run_materialCost => 'Material cost';

  @override
  String get run_extraCost => 'Extra cost';

  @override
  String get run_totalCost => 'Total cost';

  @override
  String get run_start => 'Start';

  @override
  String get run_complete => 'Complete';

  @override
  String get run_completeTitle => 'Complete the run';

  @override
  String get run_completeBody =>
      'Enter what you counted. The stock posting starts when you confirm.';

  @override
  String get run_needActual => 'Enter a valid quantity on every line.';

  @override
  String get run_started => 'The run started.';

  @override
  String get run_completed => 'The run is complete.';

  @override
  String get run_cancel => 'Cancel run';

  @override
  String get run_cancelBody => 'The run stops. A started run cannot continue.';

  @override
  String get run_cancelled => 'The run is cancelled.';

  @override
  String get run_cancelReason => 'Cancellation reason';

  @override
  String get run_resend => 'Resend stock posting';

  @override
  String get run_resendTitle => 'Resend the stock posting?';

  @override
  String get run_resendBody =>
      'The server posts the run\'s stock effects again with the same record.';

  @override
  String get run_resent => 'The stock posting was sent again.';

  @override
  String get run_reverse => 'Reverse run';

  @override
  String get run_reverseTitle => 'Reverse this run?';

  @override
  String get run_reverseBody =>
      'The stock movement is undone and the run is closed. This cannot be undone.';

  @override
  String get run_reversed => 'The run is reversed.';

  @override
  String get run_continue => 'Continue';

  @override
  String get run_startedAt => 'Started';

  @override
  String get run_completedAt => 'Completed';

  @override
  String get fuel_title => 'Fuel';

  @override
  String get fuel_new => 'Record fuel';

  @override
  String get fuel_empty => 'No fuel records yet';

  @override
  String get fuel_emptyBody => 'Record diesel or petrol against a machine to keep its cost honest.';

  @override
  String get fuel_equipment => 'Equipment';

  @override
  String get fuel_item => 'Fuel item';

  @override
  String get fuel_quantity => 'Quantity';

  @override
  String get fuel_date => 'Business date';

  @override
  String get fuel_hours => 'Hours run';

  @override
  String get fuel_note => 'Note';

  @override
  String get fuel_save => 'Record';

  @override
  String get fuel_recorded => 'The fuel record was saved.';

  @override
  String get fuel_void => 'Void record';

  @override
  String get fuel_voidBody =>
      'The record is voided and its stock effect is undone. Give the reason.';

  @override
  String get fuel_voided => 'The fuel record was voided.';

  @override
  String get fuel_voidReason => 'Void reason';

  @override
  String get fuel_reasonHint => 'Why is this record voided?';

  @override
  String get fuel_unitCost => 'Unit cost';

  @override
  String get fuel_statusConfirmed => 'Confirmed';

  @override
  String get fuel_statusVoided => 'Voided';

  @override
  String get fuel_needEquipment => 'Choose the equipment and the fuel item.';

  @override
  String get fuel_needQuantity => 'Enter a valid quantity.';

  @override
  String get reports_title => 'Production reports';

  @override
  String get reports_waste => 'Waste';

  @override
  String get reports_output => 'Output';

  @override
  String get reports_fuel => 'Fuel';

  @override
  String get reports_thisWeek => 'This week';

  @override
  String get reports_thisMonth => 'This month';

  @override
  String get reports_lastMonth => 'Last month';

  @override
  String get reports_chooseRange => 'Choose a date range';

  @override
  String get reports_planned => 'Planned';

  @override
  String get reports_actual => 'Actual';

  @override
  String get reports_wasteQty => 'Waste';

  @override
  String get reports_wastePercent => 'Waste %';

  @override
  String get reports_good => 'Good';

  @override
  String get reports_reject => 'Rejected';

  @override
  String get reports_runs => 'Runs';

  @override
  String get reports_cost => 'Cost';

  @override
  String get reports_quantity => 'Quantity';

  @override
  String get reports_logs => 'Records';

  @override
  String get reports_equipment => 'Equipment';

  @override
  String get reports_material => 'Material';

  @override
  String get reports_item => 'Item';

  @override
  String get reports_run => 'Run';

  @override
  String get reports_rows => 'Rows';

  @override
  String get reports_share => 'Share CSV';

  @override
  String get reports_chartWaste => 'Waste per material: planned and actual';

  @override
  String get reports_chartOutput => 'Output per item: good and rejected';

  @override
  String get reports_chartFuel => 'Fuel per equipment';

  @override
  String get reports_emptyBody => 'No rows in this period.';

  @override
  String get hr_title => 'HR';

  @override
  String get hr_workers => 'Workers';

  @override
  String get hr_attendance => 'Attendance';

  @override
  String get hr_adjustments => 'Wage adjustments';

  @override
  String get hr_payroll => 'Payroll';

  @override
  String get workers_searchHint => 'Search workers';

  @override
  String get workers_empty => 'No workers yet';

  @override
  String get workers_emptyBody => 'Add the first worker to start the roll-call.';

  @override
  String get workers_new => 'New worker';

  @override
  String get workers_edit => 'Edit worker';

  @override
  String get workers_detail => 'Worker';

  @override
  String get workers_save => 'Save worker';

  @override
  String get workers_created => 'The worker was added.';

  @override
  String get workers_updated => 'The worker was saved.';

  @override
  String get workers_code => 'Code';

  @override
  String get workers_fullName => 'Full name';

  @override
  String get workers_phone => 'Phone';

  @override
  String get workers_jobTitle => 'Job title';

  @override
  String get workers_hireDate => 'Hire date';

  @override
  String get workers_terminationDate => 'Termination date';

  @override
  String get workers_status => 'Status';

  @override
  String get workers_payType => 'Pay type';

  @override
  String get workers_payTypeDaily => 'Daily';

  @override
  String get workers_payTypeMonthly => 'Monthly';

  @override
  String get workers_payCurrency => 'Pay currency';

  @override
  String get workers_notes => 'Notes';

  @override
  String get workers_statusActive => 'Active';

  @override
  String get workers_statusInactive => 'Inactive';

  @override
  String get workers_statusTerminated => 'Terminated';

  @override
  String get workers_rates => 'Pay history';

  @override
  String get workers_ratesEmpty => 'No rate recorded';

  @override
  String get workers_ratesEmptyBody => 'Add the first rate so payroll can pay this worker.';

  @override
  String get workers_addRate => 'Add rate';

  @override
  String get workers_rate => 'Rate';

  @override
  String get workers_rateCurrency => 'Currency';

  @override
  String get workers_effectiveFrom => 'From';

  @override
  String get workers_effectiveTo => 'To';

  @override
  String get workers_rateOpenEnded => 'Still in force';

  @override
  String get workers_rateSaved => 'The rate was added.';

  @override
  String get workers_rateOverlap => 'This period overlaps an existing rate period.';

  @override
  String get workers_rateInvalidPeriod => 'The end date must not be before the start date.';

  @override
  String get workers_fieldRequired => 'This field is required.';

  @override
  String get workers_fieldCode => 'Use 1 to 20 letters, digits, dot, dash or underscore.';

  @override
  String get workers_fieldName => 'Enter the worker\'s name.';

  @override
  String get workers_fieldJobTitle => 'Enter a job title of at most 80 characters.';

  @override
  String get workers_fieldPhone => 'Enter a phone number of at most 20 characters.';

  @override
  String get workers_fieldDate => 'Enter a date.';

  @override
  String get workers_pickDate => 'Pick date';

  @override
  String get workers_clearDate => 'Clear date';

  @override
  String get workers_rateInvalid => 'Enter an amount above zero with at most two decimals.';

  @override
  String get workers_noDate => 'No date';

  @override
  String get attendance_title => 'Attendance';

  @override
  String get attendance_previousDay => 'Previous day';

  @override
  String get attendance_nextDay => 'Next day';

  @override
  String get attendance_pickDate => 'Pick a day';

  @override
  String get attendance_present => 'Present';

  @override
  String get attendance_absent => 'Absent';

  @override
  String get attendance_halfDay => 'Half day';

  @override
  String get attendance_paidLeave => 'Paid leave';

  @override
  String get attendance_unpaidLeave => 'Unpaid leave';

  @override
  String get attendance_holiday => 'Holiday';

  @override
  String get attendance_summaryPresent => 'Present';

  @override
  String get attendance_summaryAbsent => 'Absent';

  @override
  String get attendance_summaryOther => 'Other';

  @override
  String get attendance_summaryUnmarked => 'Not marked';

  @override
  String get attendance_recorded => 'Recorded';

  @override
  String get attendance_saveOne => 'Save this worker';

  @override
  String get attendance_details => 'Overtime and note';

  @override
  String get attendance_correct => 'Correct record';

  @override
  String get attendance_overtime => 'Overtime hours';

  @override
  String get attendance_overtimeInvalid => 'Enter hours up to 999 with at most two decimals.';

  @override
  String get attendance_note => 'Note';

  @override
  String get attendance_submit => 'Save the day';

  @override
  String get attendance_confirmTitle => 'Save the roll-call?';

  @override
  String attendance_confirmBody(int count) {
    return '$count records will be saved.';
  }

  @override
  String attendance_saved(int count) {
    return '$count records were saved.';
  }

  @override
  String get attendance_savedOne => 'The record was saved.';

  @override
  String get attendance_empty => 'No active workers';

  @override
  String get attendance_emptyBody => 'Add or reactivate a worker before the roll-call.';

  @override
  String get attendance_needStatus => 'Mark at least one worker first.';

  @override
  String get attendance_duplicate => 'A record already exists for this worker and day.';

  @override
  String get attendance_correctBody =>
      'A second record for the same worker and day is refused by the server.';

  @override
  String get attendance_draftRestored => 'An unfinished draft for this day was restored.';

  @override
  String attendance_overtimeShort(String hours) {
    return 'Overtime $hours h';
  }

  @override
  String get attendance_readOnly => 'You can view the roll-call but not record it.';

  @override
  String get attendance_sheetTitle => 'Details';

  @override
  String get attendance_worker => 'Worker';

  @override
  String get attendance_status => 'Status';

  @override
  String get adjustments_title => 'Wage adjustments';

  @override
  String get adjustments_empty => 'No adjustments yet';

  @override
  String get adjustments_emptyBody => 'Record an advance, deduction or bonus.';

  @override
  String get adjustments_new => 'New adjustment';

  @override
  String get adjustments_kind => 'Type';

  @override
  String get adjustments_kindAdvance => 'Advance';

  @override
  String get adjustments_kindDeduction => 'Deduction';

  @override
  String get adjustments_kindBonus => 'Bonus';

  @override
  String get adjustments_kindOvertimePay => 'Overtime pay';

  @override
  String get adjustments_statusActive => 'Active';

  @override
  String get adjustments_statusApplied => 'Applied';

  @override
  String get adjustments_statusVoided => 'Voided';

  @override
  String get adjustments_amount => 'Amount';

  @override
  String get adjustments_currency => 'Currency';

  @override
  String get adjustments_fxRate => 'Exchange rate';

  @override
  String get adjustments_fxRateHint => 'Base units per one unit of the chosen currency.';

  @override
  String get adjustments_businessDate => 'Date';

  @override
  String get adjustments_method => 'Payment method';

  @override
  String get adjustments_methodCash => 'Cash';

  @override
  String get adjustments_methodBankTransfer => 'Bank transfer';

  @override
  String get adjustments_methodOther => 'Other';

  @override
  String get adjustments_account => 'Account';

  @override
  String get adjustments_noAccount => 'No account';

  @override
  String get adjustments_noAccounts => 'No account is available.';

  @override
  String get adjustments_reason => 'Reason';

  @override
  String get adjustments_advanceOnly => 'The method and account apply to advances.';

  @override
  String get adjustments_save => 'Record adjustment';

  @override
  String get adjustments_saved => 'The adjustment was recorded.';

  @override
  String get adjustments_void => 'Void adjustment';

  @override
  String get adjustments_voidTitle => 'Void this adjustment?';

  @override
  String get adjustments_voidBody =>
      'The adjustment is reversed and will not be applied to payroll.';

  @override
  String get adjustments_voided => 'The adjustment was voided.';

  @override
  String get adjustments_voidReason => 'Void reason';

  @override
  String get adjustments_worker => 'Worker';

  @override
  String get adjustments_allWorkers => 'All workers';

  @override
  String get adjustments_anyDate => 'Any date';

  @override
  String get adjustments_period => 'Period';

  @override
  String get adjustments_from => 'From';

  @override
  String get adjustments_to => 'To';

  @override
  String get adjustments_clearFilters => 'Clear filters';

  @override
  String get adjustments_needWorker => 'Choose a worker first.';

  @override
  String get adjustments_needAmount => 'Enter an amount above zero.';

  @override
  String get adjustments_needFx => 'Enter an exchange rate above zero.';

  @override
  String get adjustments_appliedHint => 'Applied by payroll and cannot be voided.';

  @override
  String get adjustments_voidedHint => 'This adjustment is voided.';

  @override
  String get adjustments_fxInvalid => 'Enter an exchange rate with at most six decimals.';

  @override
  String get adjustments_pickWorker => 'Choose worker';

  @override
  String get adjustments_reasonTooLong => 'The reason is too long.';

  @override
  String get adjustments_detail => 'Adjustment';

  @override
  String get adjustments_searchWorker => 'Search workers';

  @override
  String get adjustments_noWorker => 'No matching worker.';

  @override
  String get payroll_title => 'Payroll';

  @override
  String get payroll_empty => 'No payroll periods yet';

  @override
  String get payroll_emptyBody => 'Open a period to calculate wages.';

  @override
  String get payroll_new => 'New period';

  @override
  String get payroll_create => 'Open period';

  @override
  String get payroll_created => 'The period was opened.';

  @override
  String get payroll_name => 'Name';

  @override
  String get payroll_startDate => 'Start date';

  @override
  String get payroll_endDate => 'End date';

  @override
  String get payroll_statusDraft => 'Draft';

  @override
  String get payroll_statusCalculated => 'Calculated';

  @override
  String get payroll_statusApproved => 'Approved';

  @override
  String get payroll_statusPaid => 'Paid';

  @override
  String get payroll_statusCancelled => 'Cancelled';

  @override
  String get payroll_allStatuses => 'All';

  @override
  String get payroll_calculate => 'Calculate';

  @override
  String get payroll_calculateTitle => 'Calculate this period?';

  @override
  String get payroll_calculateBody =>
      'The items snapshot is built once from the active workers, their rates and the day records.';

  @override
  String get payroll_calculated => 'The period was calculated.';

  @override
  String get payroll_fxTitle => 'Exchange rates';

  @override
  String get payroll_fxBody => 'Enter the base-currency rate for every worker currency.';

  @override
  String payroll_fxRate(String currency) {
    return '$currency rate';
  }

  @override
  String get payroll_fxRateInvalid => 'Enter a rate above zero with at most six decimals.';

  @override
  String payroll_fxBaseNote(String currency) {
    return 'Base currency: $currency (rate 1).';
  }

  @override
  String get payroll_noFx => 'All active workers are paid in the base currency.';

  @override
  String get payroll_approve => 'Approve';

  @override
  String get payroll_approveTitle => 'Approve this period?';

  @override
  String get payroll_approveBody =>
      'Approval freezes the calculated items. The period cannot be recalculated after this.';

  @override
  String get payroll_approved => 'The period was approved.';

  @override
  String get payroll_cancel => 'Cancel period';

  @override
  String get payroll_cancelTitle => 'Cancel this period?';

  @override
  String get payroll_cancelBody => 'The period is closed and cannot be paid.';

  @override
  String get payroll_cancelled => 'The period was cancelled.';

  @override
  String get payroll_confirm => 'Confirm';

  @override
  String get payroll_cancelReason => 'Cancel reason';

  @override
  String get payroll_items => 'Items';

  @override
  String get payroll_itemsEmpty => 'No items yet';

  @override
  String get payroll_itemsEmptyBody => 'Calculate the period to build the items.';

  @override
  String get payroll_worker => 'Worker';

  @override
  String get payroll_payType => 'Pay type';

  @override
  String get payroll_rate => 'Rate';

  @override
  String get payroll_fxUsed => 'Rate used';

  @override
  String get payroll_daysWorked => 'Days worked';

  @override
  String get payroll_gross => 'Gross';

  @override
  String get payroll_overtime => 'Overtime';

  @override
  String get payroll_bonus => 'Bonus';

  @override
  String get payroll_deduction => 'Deduction';

  @override
  String get payroll_advance => 'Advance recovered';

  @override
  String get payroll_net => 'Net pay';

  @override
  String get payroll_netBase => 'Net in base currency';

  @override
  String get payroll_totals => 'Totals';

  @override
  String get payroll_totalNetBase => 'Total net in the base currency';

  @override
  String payroll_totalCurrency(String currency) {
    return 'Total net ($currency)';
  }

  @override
  String get payroll_itemPending => 'Pending';

  @override
  String get payroll_itemPaid => 'Paid';

  @override
  String get payroll_needName => 'Enter a period name.';

  @override
  String get payroll_invalidRange => 'The end date must not be before the start date.';

  @override
  String get payroll_period => 'Period';

  @override
  String get payroll_version => 'Version';

  @override
  String get payroll_confirmedAt => 'Approved at';

  @override
  String get payroll_paidAt => 'Paid at';

  @override
  String get payroll_waitingApproval => 'Waiting for approval';

  @override
  String get finance_accountsTitle => 'Accounts';

  @override
  String get finance_accountsEmpty => 'No accounts yet';

  @override
  String get finance_accountsEmptyBody => 'Open the first cashbox or bank account.';

  @override
  String get finance_newAccount => 'New account';

  @override
  String get finance_createTitle => 'Open account';

  @override
  String get finance_balancesTitle => 'Balances by currency';

  @override
  String finance_totalCurrency(String currency) {
    return 'Total ($currency)';
  }

  @override
  String get finance_accountType => 'Account type';

  @override
  String get finance_typeCash => 'Cashbox';

  @override
  String get finance_typeBank => 'Bank account';

  @override
  String get finance_balance => 'Balance';

  @override
  String get finance_code => 'Code';

  @override
  String get finance_name => 'Name';

  @override
  String get finance_currency => 'Currency';

  @override
  String get finance_openingBalance => 'Opening balance';

  @override
  String get finance_openingDate => 'Opening date';

  @override
  String get finance_isDefault => 'Default account';

  @override
  String get finance_isDefaultHint => 'Use this account as the default for its currency.';

  @override
  String get finance_default => 'Default';

  @override
  String get finance_inactive => 'Inactive';

  @override
  String get finance_save => 'Save account';

  @override
  String get finance_created => 'The account was opened.';

  @override
  String get finance_fieldRequired => 'This field is required.';

  @override
  String get finance_fieldCode => 'Use 1 to 20 letters, digits, dot, dash or underscore.';

  @override
  String get finance_fieldName => 'Use at most 80 characters.';

  @override
  String get finance_fieldAmount => 'Enter an amount of at most two decimals.';

  @override
  String get finance_expensesTitle => 'Expenses';

  @override
  String get finance_expensesEmpty => 'No expenses yet';

  @override
  String get finance_expensesEmptyBody => 'Record the first expense to see it here.';

  @override
  String get finance_newExpense => 'New expense';

  @override
  String get finance_expenseCreateTitle => 'Record expense';

  @override
  String get finance_expenseDetailTitle => 'Expense details';

  @override
  String get finance_expenseCategory => 'Category';

  @override
  String get finance_expenseChooseCategory => 'Choose a category';

  @override
  String get finance_expenseNoCategories => 'No expense categories available.';

  @override
  String get finance_expenseAccount => 'Account';

  @override
  String get finance_expenseChooseAccount => 'Choose an account';

  @override
  String get finance_expenseNoAccounts => 'No active account in this currency.';

  @override
  String get finance_expenseAmount => 'Amount';

  @override
  String get finance_expenseDate => 'Expense date';

  @override
  String get finance_expenseNote => 'Note';

  @override
  String get finance_expenseSave => 'Save expense';

  @override
  String get finance_expenseCreated => 'The expense was recorded.';

  @override
  String get finance_expenseNoteTooLong => 'Use at most 2000 characters.';

  @override
  String get finance_expenseAllCategories => 'All categories';

  @override
  String get finance_expenseAllAccounts => 'All accounts';

  @override
  String get finance_expenseAllStatuses => 'All statuses';

  @override
  String get finance_expenseAnyDate => 'Any date';

  @override
  String get finance_expenseClearFilters => 'Clear filters';

  @override
  String get finance_expensePayee => 'Payee';

  @override
  String get finance_expenseReference => 'Reference';

  @override
  String get finance_expenseEquipment => 'Equipment';

  @override
  String get finance_expenseAmountBase => 'Amount (base currency)';

  @override
  String get finance_expenseFxRate => 'Exchange rate';

  @override
  String get finance_expenseVoidedAt => 'Voided at';

  @override
  String get finance_statusConfirmed => 'Confirmed';

  @override
  String get finance_statusVoided => 'Voided';

  @override
  String get finance_transfersTitle => 'Transfers';

  @override
  String get finance_transfersEmpty => 'No transfers yet';

  @override
  String get finance_transfersEmptyBody => 'Record the first transfer to see it here.';

  @override
  String get finance_newTransfer => 'New transfer';

  @override
  String get finance_transferCreateTitle => 'Record transfer';

  @override
  String get finance_transferDetailTitle => 'Transfer details';

  @override
  String get finance_transferFromAccount => 'From account';

  @override
  String get finance_transferToAccount => 'To account';

  @override
  String get finance_transferChooseAccount => 'Choose an account';

  @override
  String get finance_transferNoAccounts => 'No active account is available.';

  @override
  String get finance_transferAmount => 'Amount';

  @override
  String get finance_transferFromAmount => 'Amount sent';

  @override
  String get finance_transferToAmount => 'Amount received';

  @override
  String get finance_transferRate => 'Exchange rate';

  @override
  String get finance_transferRateRequired => 'Enter an exchange rate for this transfer.';

  @override
  String get finance_transferRateInvalid => 'Enter a positive rate of at most six decimals.';

  @override
  String finance_transferOfficialRate(String rate) {
    return 'Official rate: $rate';
  }

  @override
  String get finance_transferNoOfficialRate => 'No official rate is available; enter one.';

  @override
  String finance_transferRateValue(String foreign, String rate, String base) {
    return '1 $foreign = $rate $base';
  }

  @override
  String get finance_transferImpliedRate => 'Implied rate';

  @override
  String finance_transferImpliedRateValue(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String get finance_transferNote => 'Note';

  @override
  String get finance_transferNoteTooLong => 'Use at most 2000 characters.';

  @override
  String get finance_transferDate => 'Transfer date';

  @override
  String get finance_transferSave => 'Record transfer';

  @override
  String get finance_transferCreated => 'The transfer was recorded.';

  @override
  String get finance_transferConfirmTitle => 'Record this transfer?';

  @override
  String get finance_transferConfirm => 'Confirm';

  @override
  String get finance_transferSameAccount => 'The source and destination accounts are the same';

  @override
  String get finance_transferUnsupportedCurrency =>
      'One side of a currency exchange must be the base currency.';

  @override
  String get finance_transferAllAccounts => 'All accounts';

  @override
  String get finance_transferAllStatuses => 'All statuses';

  @override
  String get finance_transferAnyDate => 'Any date';

  @override
  String get finance_transferClearFilters => 'Clear filters';

  @override
  String get finance_transferVoidedAt => 'Voided at';

  @override
  String get finance_ratesTitle => 'Exchange rates';

  @override
  String get finance_newRate => 'New rate';

  @override
  String get finance_rateCreateTitle => 'Record exchange rate';

  @override
  String get finance_currentRatesTitle => 'Current rates';

  @override
  String get finance_rateHistoryTitle => 'Rate history';

  @override
  String get finance_baseCurrency => 'Base currency';

  @override
  String finance_rateValue(String currency, String rate, String base) {
    return '1 $currency = $rate $base';
  }

  @override
  String get finance_rateMissing => 'No rate recorded';

  @override
  String finance_rateEffectiveAt(String at) {
    return 'Effective from $at';
  }

  @override
  String get finance_rateScheduled => 'Scheduled';

  @override
  String get finance_rateHistoryEmpty => 'No rates recorded yet.';

  @override
  String get finance_rateLoadMore => 'Load more';

  @override
  String get finance_rateLoadMoreError => 'Could not load more rates.';

  @override
  String get finance_rateCurrency => 'Currency';

  @override
  String get finance_rateLabel => 'Rate';

  @override
  String finance_rateCurrentHint(String rate) {
    return 'Current official rate: $rate';
  }

  @override
  String get finance_rateNoCurrentHint => 'No current official rate is available; enter one.';

  @override
  String get finance_rateRequired => 'Enter a rate.';

  @override
  String get finance_rateInvalid => 'Enter a positive rate of at most six decimals.';

  @override
  String get finance_rateEffectiveDate => 'Effective date';

  @override
  String get finance_rateConfirmTitle => 'Record this exchange rate?';

  @override
  String get finance_rateConfirmBody =>
      'This rate will be used for new documents from its effective date.';

  @override
  String get finance_rateConfirm => 'Confirm';

  @override
  String get finance_rateSave => 'Record rate';

  @override
  String get finance_rateCreated => 'The exchange rate was recorded.';

  @override
  String get finance_rateNoCurrencies => 'No non-base currencies are configured.';

  @override
  String get payroll_pay => 'Pay';

  @override
  String get payroll_payTitle => 'Pay this item?';

  @override
  String get payroll_payBody => 'The payment is recorded and cannot be undone here.';

  @override
  String get payroll_payMethod => 'Payment method';

  @override
  String get payroll_payAccount => 'Account';

  @override
  String get payroll_payNoAccount => 'No account';

  @override
  String get payroll_payReference => 'Reference';

  @override
  String get payroll_payDate => 'Payment date';

  @override
  String get payroll_payNote => 'Note';

  @override
  String get payroll_payConfirm => 'Confirm payment';

  @override
  String get payroll_paidItem => 'The payment was recorded.';

  @override
  String get payroll_receiptTitle => 'Wage payment receipt';

  @override
  String get payroll_receiptOpen => 'Receipt';

  @override
  String get payroll_receiptShare => 'Share the receipt';

  @override
  String get payroll_receiptPeriod => 'Payroll period';

  @override
  String get payroll_receiptMethod => 'Payment method';

  @override
  String get payroll_receiptAccount => 'Account';

  @override
  String get payroll_receiptReference => 'Reference';

  @override
  String get payroll_receiptDate => 'Payment date';

  @override
  String get payroll_receiptNet => 'Net pay';

  @override
  String get payroll_receiptNetBase => 'Net pay in the base currency';

  @override
  String get payroll_receiptNote => 'Note';

  @override
  String get finance_reportsTitle => 'Financial reports';

  @override
  String get finance_reportProfitLoss => 'Profit & loss';

  @override
  String get finance_reportCashFlow => 'Cash flow';

  @override
  String get finance_reportExpenses => 'Expenses by category';

  @override
  String get finance_reportTankCost => 'Tank cost';

  @override
  String get finance_reportThisMonth => 'This month';

  @override
  String get finance_reportLastMonth => 'Last month';

  @override
  String get finance_reportThisYear => 'This year';

  @override
  String get finance_reportChooseRange => 'Choose a date range';

  @override
  String get finance_reportPeriod => 'Period';

  @override
  String finance_reportPeriodRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get finance_reportCurrency => 'Currency';

  @override
  String get finance_reportCurrencyAll => 'All currencies';

  @override
  String finance_reportAsOf(String at) {
    return 'As of $at';
  }

  @override
  String finance_reportBaseOnly(String currency) {
    return 'This report is only available in the base currency ($currency); amounts are shown in $currency.';
  }

  @override
  String get finance_reportNoRows => 'No rows in this period.';

  @override
  String get finance_reportShareCsv => 'Share CSV';

  @override
  String get finance_reportSharePdf => 'Share PDF';

  @override
  String get finance_reportShared => 'The report was shared.';

  @override
  String get finance_reportShareFailed => 'Could not share the report.';

  @override
  String get finance_reportCsvMetric => 'Metric';

  @override
  String get finance_reportCsvAmount => 'Amount';

  @override
  String get finance_plRevenue => 'Revenue';

  @override
  String get finance_plReturns => 'Returns';

  @override
  String get finance_plCostOfGoods => 'Cost of goods sold';

  @override
  String get finance_plGrossProfit => 'Gross profit';

  @override
  String get finance_plExpenses => 'Expenses';

  @override
  String get finance_plWages => 'Wages';

  @override
  String get finance_plNetProfit => 'Net profit';

  @override
  String get finance_cashOpening => 'Opening balance';

  @override
  String get finance_cashInflow => 'Inflow';

  @override
  String get finance_cashOutflow => 'Outflow';

  @override
  String get finance_cashNet => 'Net';

  @override
  String get finance_cashNetBase => 'Net (base currency)';

  @override
  String get finance_cashClosing => 'Closing balance';

  @override
  String get finance_cashNetBaseTotal => 'Net total (base currency)';

  @override
  String get finance_cashByCurrency => 'By currency';

  @override
  String get finance_cashAccounts => 'Accounts';

  @override
  String get finance_expenseReportTotal => 'Total expenses';

  @override
  String get finance_tankGoodUnits => 'Good units';

  @override
  String get finance_tankMaterials => 'Materials cost';

  @override
  String get finance_tankFuel => 'Fuel cost';

  @override
  String get finance_tankWages => 'Wages cost';

  @override
  String get finance_tankTotal => 'Total cost';

  @override
  String get finance_tankTotals => 'Cost totals';

  @override
  String get finance_tankUnitCost => 'Unit cost';

  @override
  String get finance_tankItem => 'Produced item';

  @override
  String get finance_chartProfitLoss => 'Profit and loss';

  @override
  String get finance_chartCashFlow => 'Cash flow by account';

  @override
  String get finance_chartExpenses => 'Expenses by category';

  @override
  String get finance_chartTankCost => 'Tank cost by item';

  @override
  String get admin_title => 'Users';

  @override
  String get admin_newUser => 'New user';

  @override
  String get admin_emptyTitle => 'No users';

  @override
  String get admin_emptyBody => 'No user matches these filters.';

  @override
  String get admin_filterPending => 'Pending';

  @override
  String get admin_filterActive => 'Active';

  @override
  String get admin_filterSuspended => 'Suspended';

  @override
  String get admin_filterAdmin => 'Administrators';

  @override
  String get admin_filterStaff => 'Staff';

  @override
  String get admin_filterCustomer => 'Customers';

  @override
  String admin_lastLogin(String at) {
    return 'Last login: $at';
  }

  @override
  String get admin_editPermissions => 'Permissions';

  @override
  String get admin_ownAccount => 'This is your account';

  @override
  String get admin_statusPending => 'Pending';

  @override
  String get admin_statusActive => 'Active';

  @override
  String get admin_statusSuspended => 'Suspended';

  @override
  String get admin_suspend => 'Suspend';

  @override
  String get admin_activate => 'Activate';

  @override
  String admin_suspendTitle(String name) {
    return 'Suspend $name?';
  }

  @override
  String get admin_suspendBody => 'The account loses access at once and all its sessions end.';

  @override
  String get admin_suspendConfirm => 'Suspend';

  @override
  String admin_activateTitle(String name) {
    return 'Activate $name?';
  }

  @override
  String get admin_activateBody => 'The account can sign in again.';

  @override
  String get admin_activateConfirm => 'Activate';

  @override
  String get admin_suspended => 'The user was suspended.';

  @override
  String get admin_activated => 'The user was activated.';

  @override
  String get admin_selfProtected =>
      'You cannot suspend your own account or change its permissions.';

  @override
  String get admin_createTitle => 'New user';

  @override
  String get admin_fullName => 'Full name';

  @override
  String get admin_email => 'Email';

  @override
  String get admin_phone => 'Phone (international, e.g. +963...)';

  @override
  String get admin_role => 'Role';

  @override
  String get admin_locale => 'Language';

  @override
  String get admin_localeAr => 'Arabic';

  @override
  String get admin_localeEn => 'English';

  @override
  String get admin_permissionsTitle => 'Permissions';

  @override
  String get admin_permissionsHint => 'Choose a preset, then adjust it as you need.';

  @override
  String get admin_permissionsAdminNote => 'Administrators hold every permission automatically.';

  @override
  String admin_selectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get admin_save => 'Save permissions';

  @override
  String get admin_created => 'The user was created. They receive a sign-in invitation.';

  @override
  String get admin_permissionsSaved => 'The permissions were saved.';

  @override
  String get admin_fieldRequired => 'This field is required.';

  @override
  String get admin_fieldName => 'Enter a name of at most 120 characters.';

  @override
  String get admin_fieldEmail => 'Enter a valid email address.';

  @override
  String get admin_fieldPhone => 'Enter a phone number in international format, e.g. +963...';

  @override
  String get admin_noPermissionEdit =>
      'Open a staff user from the users list to change permissions.';

  @override
  String get admin_errorSelf => 'You cannot do this to your own account.';

  @override
  String get admin_moduleUsers => 'Users';

  @override
  String get admin_moduleInventory => 'Inventory';

  @override
  String get admin_moduleProcurement => 'Procurement';

  @override
  String get admin_moduleProduction => 'Production';

  @override
  String get admin_moduleSales => 'Sales';

  @override
  String get admin_moduleHr => 'HR';

  @override
  String get admin_moduleFinance => 'Finance';

  @override
  String get admin_moduleReports => 'Reports';

  @override
  String get admin_permUsersManage => 'Manage users';

  @override
  String get admin_permInventoryRead => 'View inventory';

  @override
  String get admin_permInventoryWrite => 'Manage items and categories';

  @override
  String get admin_permInventoryAdjust => 'Stocktakes and adjustments';

  @override
  String get admin_permProcurementRead => 'View procurement';

  @override
  String get admin_permProcurementWrite => 'Manage suppliers and purchase invoices';

  @override
  String get admin_permProcurementPay => 'Pay suppliers';

  @override
  String get admin_permProductionRead => 'View production';

  @override
  String get admin_permProductionWrite => 'Manage equipment, recipes, runs and fuel';

  @override
  String get admin_permSalesRead => 'View sales';

  @override
  String get admin_permSalesWrite => 'Manage customers and orders';

  @override
  String get admin_permSalesConfirm => 'Confirm orders and invoices';

  @override
  String get admin_permSalesPay => 'Record payments';

  @override
  String get admin_permSalesVoid => 'Void invoices and returns';

  @override
  String get admin_permSalesOverrideCredit => 'Override credit limit';

  @override
  String get admin_permSalesOverridePrice => 'Override price';

  @override
  String get admin_permHrRead => 'View HR';

  @override
  String get admin_permHrWrite => 'Manage workers, attendance and adjustments';

  @override
  String get admin_permPayrollApprove => 'Approve payroll';

  @override
  String get admin_permPayrollPay => 'Pay payroll';

  @override
  String get admin_permFinanceRead => 'View accounts';

  @override
  String get admin_permFinanceWrite => 'Manage accounts, expenses and transfers';

  @override
  String get admin_permRatesWrite => 'Set exchange rates';

  @override
  String get admin_permReportsRead => 'View reports';

  @override
  String get admin_permCostsRead => 'View costs';

  @override
  String get admin_permAuditRead => 'View audit log';

  @override
  String get admin_presetSalesClerk => 'Sales clerk';

  @override
  String get admin_presetWarehouse => 'Warehouse keeper';

  @override
  String get admin_presetProduction => 'Production supervisor';

  @override
  String get admin_presetHr => 'HR officer';

  @override
  String get admin_presetAccountant => 'Accountant';

  @override
  String get admin_presetReadOnly => 'Read-only overview';

  @override
  String get settings_sessions => 'Session and sign-out';

  @override
  String get settings_sessions_helper =>
      'Signing out ends this session on this device. A session revoked elsewhere ends on the next request.';

  @override
  String settings_signed_in_as(String role) {
    return 'Signed in as $role';
  }

  @override
  String get settings_diagnostics => 'Diagnostics';

  @override
  String get settings_diagnostics_helper =>
      'Share the app, build and support codes with support. The report has no personal data.';

  @override
  String get settings_about => 'About';

  @override
  String get settings_version => 'Version';

  @override
  String get settings_contract => 'Contract version';

  @override
  String get settings_updates => 'Updates';

  @override
  String settings_update_available(String latest, String current) {
    return 'Version $latest is available. You have $current.';
  }

  @override
  String get update_soft_title => 'Update available';

  @override
  String update_soft_body(String latest, String current) {
    return 'Version $latest is available. You have $current. Install the new version when you can.';
  }

  @override
  String get update_soft_later => 'Later';

  @override
  String get device_root_warning_title => 'This device appears to be rooted';

  @override
  String get device_root_warning_body =>
      'This is only a warning. The app still works, and the server keeps checking every action. For payroll and payment work, use a phone that is not rooted.';

  @override
  String get diagnostics_timings => 'API timings';

  @override
  String get diagnostics_noTimings => 'No requests yet';

  @override
  String get notifications_permission_title => 'Turn on notifications?';

  @override
  String get notifications_permission_body =>
      'Get notified about order updates and account activity. You can skip this and the app still works.';

  @override
  String get notifications_permission_allow => 'Turn on';

  @override
  String get notifications_permission_not_now => 'Not now';

  @override
  String get settings_notifications => 'Notifications';

  @override
  String get notifications_status_on => 'Notifications are on for this device.';

  @override
  String get notifications_status_off =>
      'Notifications are off. Turn them on to get order and account updates.';

  @override
  String get notifications_status_blocked =>
      'Notifications are blocked. Allow them in your phone\'s settings.';
}
