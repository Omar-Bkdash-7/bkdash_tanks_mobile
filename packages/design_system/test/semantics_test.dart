import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  testWidgets('Arabic renders right-to-left and English left-to-right', (tester) async {
    await pumpBkd(tester, const BkdKeyValueRow(label: 'Total', value: '1'));
    expect(Directionality.of(tester.element(find.text('Total'))), TextDirection.rtl);

    await pumpBkd(
      tester,
      const BkdKeyValueRow(label: 'Total', value: '1'),
      locale: en,
    );
    expect(Directionality.of(tester.element(find.text('Total'))), TextDirection.ltr);
  });

  testWidgets('primary components survive 2.0x text on a narrow phone', (tester) async {
    await pumpBkd(
      tester,
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BkdSectionHeader(title: 'ملخص الفاتورة', subtitle: 'آخر تحديث اليوم'),
            BkdCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BkdDocumentHeader(
                    number: 'INV-2026-000123',
                    title: 'شركة النور للتجارة',
                    status: BkdDocumentStatus.processing,
                    statusLabel: 'قيد المعالجة',
                    version: 12,
                    trailing: const BkdBadge(label: 'SYP', tone: BkdTone.neutral),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  const BkdKeyValueRow(label: 'الإجمالي', value: '1,250,000.00', emphasized: true),
                  const BkdKeyValueRow(
                    label: 'الخصم',
                    value: '−50,000.00',
                    trailing: Icon(Icons.info_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: BkdSpacing.sm),
            Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xs,
              children: [
                for (final status in BkdDocumentStatus.values)
                  BkdStatusChip.forStatus(status, label: status.name),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            const BkdProcessingBanner(message: 'المستند قيد المعالجة، يمكنك مغادرة الشاشة.'),
            const SizedBox(height: BkdSpacing.sm),
            const BkdCurrencyStrip(
              rates: [
                BkdCurrencyRate(code: 'USD', value: '15,000.000000'),
                BkdCurrencyRate(code: 'SYP', value: '1.000000'),
              ],
              updatedAtLabel: '09:30',
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdButton(label: 'تأكيد الفاتورة', expand: true, onPressed: () {}),
            const SizedBox(height: BkdSpacing.sm),
            const BkdSearchBar(),
            const SizedBox(height: BkdSpacing.sm),
            const BkdTextField(label: 'اسم العميل', hint: 'شركة النور'),
          ],
        ),
      ),
      size: const Size(320, 800),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(BkdButton).first).height, greaterThanOrEqualTo(48));
  });

  testWidgets('the document timeline survives 1.3x text', (tester) async {
    await pumpBkd(
      tester,
      const BkdDocumentTimeline(
        steps: [
          BkdTimelineStep(
            label: 'تم الإنشاء',
            timestamp: '01/12/2026 09:10',
            state: BkdTimelineStepState.done,
          ),
          BkdTimelineStep(
            label: 'قيد المعالجة',
            note: 'بانتظار الموافقة من المستودع',
            state: BkdTimelineStepState.current,
          ),
          BkdTimelineStep(label: 'مكتمل'),
        ],
      ),
      size: const Size(320, 800),
      textScale: 1.3,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a long label is ellipsised rather than overflowing', (tester) async {
    await pumpBkd(
      tester,
      BkdButton(
        label: 'Confirm the invoice and send it to the customer immediately',
        icon: Icons.send,
        expand: true,
        onPressed: () {},
      ),
      size: const Size(240, 200),
    );

    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(
      find.text('Confirm the invoice and send it to the customer immediately'),
    );
    expect(text.overflow, TextOverflow.ellipsis);
  });
}
