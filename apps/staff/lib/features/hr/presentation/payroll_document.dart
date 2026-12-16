import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../../sales/presentation/sales_document.dart';
import '../domain/payroll.dart';
import 'hr_labels.dart';

/// The wage payment receipt of S7.5, printed and shared through the shared
/// receipt screen (S3.5).
///
/// The payroll snapshot does not carry the payment's method or reference, so
/// those rows print only when the payment details are still at hand from the
/// pay sheet that just ran.
SalesDocumentContent payrollPaymentReceipt(
  WidgetRef ref,
  AppLocalizations l10n, {
  required PayrollItem item,
  required PayrollPeriod period,
  required String workerName,
  PayrollItemPayWrite? payment,
}) {
  final PayrollItemPayWrite? pay = payment;
  final String? paymentDate = pay?.businessDate?.iso8601 ?? period.paidAt;
  return SalesDocumentContent(
    title: l10n.payroll_receiptTitle,
    heading: workerName,
    subtitle: '${period.docNo} · ${period.name}',
    rows: <DocumentRow>[
      DocumentRow(
        l10n.payroll_receiptPeriod,
        '${period.name} (${period.startDate.iso8601} – ${period.endDate.iso8601})',
      ),
      if (paymentDate != null) DocumentRow(l10n.payroll_receiptDate, paymentDate),
      if (pay != null)
        DocumentRow(l10n.payroll_receiptMethod, paymentMethodLabel(l10n, pay.method)),
      if (pay?.accountId case final String accountId)
        DocumentRow(l10n.payroll_receiptAccount, accountId),
      if (pay?.reference case final String reference)
        DocumentRow(l10n.payroll_receiptReference, reference),
      if (pay?.note case final String note) DocumentRow(l10n.payroll_receiptNote, note),
    ],
    totals: <DocumentRow>[
      DocumentRow(
        l10n.payroll_receiptNet,
        formatAmountWithCurrency(ref, item.netAmount, item.currency),
        emphasized: true,
      ),
      DocumentRow(l10n.payroll_receiptNetBase, formatBaseAmount(ref, item.netBase)),
    ],
    footer: l10n.receipt_footer,
  );
}

/// The stable file name of one item's wage payment receipt.
String payrollReceiptFileName(PayrollItem item) => receiptFileName('payroll', item.itemId);
