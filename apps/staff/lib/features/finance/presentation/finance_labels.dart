import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/account.dart';

String financeAccountTypeLabel(AppLocalizations l10n, FinanceAccountType type) => switch (type) {
  FinanceAccountType.cash => l10n.finance_typeCash,
  FinanceAccountType.bank => l10n.finance_typeBank,
};

BkdTone financeAccountTypeTone(FinanceAccountType type) => switch (type) {
  FinanceAccountType.cash => BkdTone.neutral,
  FinanceAccountType.bank => BkdTone.info,
};
