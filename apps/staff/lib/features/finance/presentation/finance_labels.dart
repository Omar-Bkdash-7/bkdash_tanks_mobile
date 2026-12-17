import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/widgets.dart';

import '../domain/account.dart';
import '../domain/expense.dart';
import '../domain/transfer.dart';

/// One exchange-rate instant in the device's local time, minute precision.
String formatRateEffectiveAt(DateTime instant) {
  final DateTime local = instant.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)} '
      '${two(local.hour)}:${two(local.minute)}';
}

String financeAccountTypeLabel(AppLocalizations l10n, FinanceAccountType type) => switch (type) {
  FinanceAccountType.cash => l10n.finance_typeCash,
  FinanceAccountType.bank => l10n.finance_typeBank,
};

BkdTone financeAccountTypeTone(FinanceAccountType type) => switch (type) {
  FinanceAccountType.cash => BkdTone.neutral,
  FinanceAccountType.bank => BkdTone.info,
};

/// The category name in the current app language, falling back to the Arabic
/// name when `nameEn` is absent and to [fallback] when the category is unknown.
String financeCategoryName(BuildContext context, ExpenseCategory? category, String fallback) {
  if (category == null) return fallback;
  final String nameEn = category.nameEn?.trim() ?? '';
  if (Localizations.localeOf(context).languageCode == 'en' && nameEn.isNotEmpty) {
    return nameEn;
  }
  return category.name;
}

String financeExpenseStatusLabel(AppLocalizations l10n, ExpenseStatus status) => switch (status) {
  ExpenseStatus.confirmed => l10n.finance_statusConfirmed,
  ExpenseStatus.voided => l10n.finance_statusVoided,
};

BkdTone financeExpenseStatusTone(ExpenseStatus status) => switch (status) {
  ExpenseStatus.confirmed => BkdTone.success,
  ExpenseStatus.voided => BkdTone.neutral,
};

String financeTransferStatusLabel(AppLocalizations l10n, TransferStatus status) => switch (status) {
  TransferStatus.confirmed => l10n.finance_statusConfirmed,
  TransferStatus.voided => l10n.finance_statusVoided,
};

BkdTone financeTransferStatusTone(TransferStatus status) => switch (status) {
  TransferStatus.confirmed => BkdTone.success,
  TransferStatus.voided => BkdTone.neutral,
};
