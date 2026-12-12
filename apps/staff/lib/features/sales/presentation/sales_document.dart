import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/invoice.dart';
import '../domain/payment.dart';
import '../domain/statement.dart';
import 'amount_text.dart';
import 'customer_labels.dart';
import 'payment_labels.dart';

/// One label/value row of a printed sales document.
final class DocumentRow {
  const DocumentRow(this.label, this.value, {this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;
}

/// One line of a printed sales document: a title, a detail and an amount.
final class DocumentLine {
  const DocumentLine({required this.title, this.detail, this.amount});

  final String title;
  final String? detail;
  final String? amount;
}

/// Everything a receipt or statement prints, already localised and formatted.
///
/// The screen renders this object and the PDF embeds the screen, so the printed
/// copy and the preview can never differ. Money stays a string the server sent:
/// the builders only format it.
final class SalesDocumentContent {
  const SalesDocumentContent({
    required this.title,
    required this.heading,
    this.subtitle,
    this.rows = const <DocumentRow>[],
    this.lines = const <DocumentLine>[],
    this.linesTitle,
    this.totals = const <DocumentRow>[],
    required this.footer,
  });

  final String title;
  final String heading;
  final String? subtitle;
  final List<DocumentRow> rows;
  final List<DocumentLine> lines;
  final String? linesTitle;
  final List<DocumentRow> totals;

  /// The short line under the document; it names the app, never a person.
  final String footer;
}

/// The receipt of S3.1/S3.2: the tender, the settlement and the allocations.
SalesDocumentContent paymentReceipt(WidgetRef ref, AppLocalizations l10n, Payment payment) {
  return SalesDocumentContent(
    title: l10n.receipt_paymentTitle,
    heading: payment.receiptNo,
    subtitle: '${payment.paymentDate.iso8601} · ${payment.customerId}',
    rows: <DocumentRow>[
      DocumentRow(l10n.receipt_customer, payment.customerId),
      DocumentRow(l10n.receipt_date, payment.paymentDate.iso8601),
      DocumentRow(l10n.payments_method, paymentMethodLabel(l10n, payment.method)),
      if (payment.reference != null) DocumentRow(l10n.payments_reference, payment.reference!),
      DocumentRow(
        l10n.payments_tenderAmount,
        formatAmountWithCurrency(ref, payment.tenderAmount, payment.tenderCurrency),
      ),
      DocumentRow(
        l10n.payments_settleAmount,
        formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
      ),
      DocumentRow(l10n.payments_rate, payment.fxRate),
      DocumentRow(
        l10n.payments_unallocated,
        formatAmountWithCurrency(ref, payment.unallocated, payment.settleCurrency),
      ),
      DocumentRow(l10n.payments_receivedBy, payment.receivedBy),
      if (payment.note != null) DocumentRow(l10n.payments_note, payment.note!),
    ],
    linesTitle: l10n.payments_allocations,
    lines: <DocumentLine>[
      for (final allocation in payment.allocations)
        DocumentLine(
          title: allocation.invoiceNo,
          amount: formatAmountWithCurrency(ref, allocation.amount, payment.settleCurrency),
        ),
    ],
    totals: <DocumentRow>[
      DocumentRow(
        l10n.receipt_total,
        formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
        emphasized: true,
      ),
    ],
    footer: l10n.receipt_footer,
  );
}

/// The counter receipt of S3.3: the invoice and the money that settled it.
SalesDocumentContent cashSaleReceipt(
  WidgetRef ref,
  AppLocalizations l10n,
  Invoice invoice,
  Payment payment,
) {
  return SalesDocumentContent(
    title: l10n.receipt_cashSaleTitle,
    heading: invoice.invoiceNo,
    subtitle: '${invoice.invoiceDate.iso8601} · ${invoice.customerName}',
    rows: <DocumentRow>[
      DocumentRow(l10n.receipt_customer, invoice.customerName),
      DocumentRow(l10n.receipt_date, invoice.invoiceDate.iso8601),
      DocumentRow(l10n.payments_method, paymentMethodLabel(l10n, payment.method)),
      DocumentRow(
        l10n.payments_tenderAmount,
        formatAmountWithCurrency(ref, payment.tenderAmount, payment.tenderCurrency),
      ),
      DocumentRow(
        l10n.payments_settleAmount,
        formatAmountWithCurrency(ref, payment.settleAmount, payment.settleCurrency),
      ),
      DocumentRow(l10n.payments_reference, payment.receiptNo),
    ],
    linesTitle: l10n.invoices_lines,
    lines: <DocumentLine>[
      for (final line in invoice.lines)
        DocumentLine(
          title: line.itemName,
          detail:
              '${line.itemSku} · ${line.quantity.toApiString()} ${line.unitCode}'
              ' · ${line.unitPrice.toApiString()}',
          amount: formatAmountWithCurrency(ref, line.lineTotal, invoice.currency),
        ),
    ],
    totals: <DocumentRow>[
      DocumentRow(
        l10n.invoices_subtotal,
        formatAmountWithCurrency(ref, invoice.subtotal, invoice.currency),
      ),
      DocumentRow(
        l10n.invoices_discount,
        formatAmountWithCurrency(ref, invoice.discountAmount, invoice.currency),
      ),
      DocumentRow(
        l10n.invoices_tax,
        formatAmountWithCurrency(ref, invoice.taxAmount, invoice.currency),
      ),
      DocumentRow(
        l10n.invoices_total,
        formatAmountWithCurrency(ref, invoice.total, invoice.currency),
        emphasized: true,
      ),
      DocumentRow(l10n.invoices_totalBase, formatBaseAmount(ref, invoice.totalBase)),
      DocumentRow(
        l10n.invoices_paid,
        formatAmountWithCurrency(ref, invoice.paidAmount, invoice.currency),
      ),
    ],
    footer: l10n.receipt_footer,
  );
}

/// The statement of S2.7 as a printable document (S3.5).
SalesDocumentContent statementDocument(
  WidgetRef ref,
  AppLocalizations l10n,
  CustomerStatement statement,
) {
  return SalesDocumentContent(
    title: l10n.receipt_statementTitle,
    heading: statement.customerName,
    subtitle: statement.currency,
    rows: <DocumentRow>[
      DocumentRow(
        l10n.receipt_opening,
        formatAmountWithCurrency(ref, statement.openingBalance, statement.currency),
      ),
    ],
    linesTitle: l10n.customers_statementEntries,
    lines: <DocumentLine>[
      for (final entry in statement.entries)
        DocumentLine(
          title: statementEntryLabel(l10n, entry.entryType),
          detail: entry.note == null
              ? entry.businessDate.iso8601
              : '${entry.businessDate.iso8601} · ${entry.note}',
          amount: formatAmountWithCurrency(ref, entry.amount, statement.currency),
        ),
    ],
    totals: <DocumentRow>[
      DocumentRow(
        l10n.receipt_closing,
        formatAmountWithCurrency(ref, statement.closingBalance, statement.currency),
        emphasized: true,
      ),
    ],
    footer: l10n.receipt_footer,
  );
}

/// A stable file name per document, so two shares of the same receipt replace
/// each other instead of filling the cache folder.
String receiptFileName(String kind, String id) {
  final String safe = id.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  return 'bkdash_${kind}_$safe';
}
