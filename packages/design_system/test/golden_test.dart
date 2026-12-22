import 'dart:io';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

const _goldenKey = Key('golden-sheet');
const _contentKey = Key('golden-content');

/// The matrix the design document asks for: ar/en, light/dark, 1.0/1.3/2.0 text.
const _locales = [ar, en];
const _scales = [1.0, 1.3, 2.0];

void main() {
  setUpAll(() async {
    // Widget tests default to the Ahem test font; load the real family so the
    // goldens show the shipped Arabic and Latin glyphs.
    await _loadFamily('IBMPlexSansArabic', [
      'IBMPlexSansArabic-Regular.ttf',
      'IBMPlexSansArabic-Medium.ttf',
      'IBMPlexSansArabic-SemiBold.ttf',
      'IBMPlexSansArabic-Bold.ttf',
    ]);
    await _loadFamily('IBMPlexSans', [
      'IBMPlexSans-Regular.ttf',
      'IBMPlexSans-Medium.ttf',
      'IBMPlexSans-SemiBold.ttf',
      'IBMPlexSans-Bold.ttf',
    ]);
    await _loadMaterialIcons();
  });

  for (final locale in _locales) {
    for (final brightness in Brightness.values) {
      for (final scale in _scales) {
        final suffix = '${locale.languageCode}_${brightness.name}_${scale.toStringAsFixed(1)}';

        // The content is measured at every text scale, so a golden is as tall
        // as its sheet instead of a phone with a dead band under it.
        final heights = switch (scale) {
          1.0 => const _Heights(
            overview: 850,
            foundations: 825,
            controls: 600,
            data: 1180,
            states: 1240,
            document: 1900,
          ),
          1.3 => const _Heights(
            overview: 950,
            foundations: 940,
            controls: 660,
            data: 1425,
            states: 1620,
            document: 2450,
          ),
          _ => const _Heights(
            overview: 1420,
            foundations: 1550,
            controls: 860,
            data: 2090,
            states: 2260,
            document: 2880,
          ),
        };

        _sheetTest(
          name: 'overview',
          suffix: suffix,
          height: heights.overview,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _DashboardSheet(height: height),
        );
        _sheetTest(
          name: 'foundations',
          suffix: suffix,
          height: heights.foundations,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _FoundationsSheet(height: height),
        );
        _sheetTest(
          name: 'controls',
          suffix: suffix,
          height: heights.controls,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _ControlsSheet(height: height),
        );
        _sheetTest(
          name: 'data',
          suffix: suffix,
          height: heights.data,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _DataSheet(height: height),
        );
        _sheetTest(
          name: 'states',
          suffix: suffix,
          height: heights.states,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _StatesSheet(height: height, scale: scale),
        );
        _sheetTest(
          name: 'document',
          suffix: suffix,
          height: heights.document,
          locale: locale,
          brightness: brightness,
          textScale: scale,
          build: (height) => _DocumentSheet(height: height),
        );
      }
    }
  }
}

/// Golden bytes are only reproducible on one rasteriser, so the comparison
/// runs on the Linux runner CI uses (`.github/workflows/ci.yml`, job
/// `goldens`, which is also how the images are made). Elsewhere the same sheet
/// is still built and laid out — an overflow or an exception fails the run —
/// but the pixels are not compared, because a Windows or macOS Skia writes a
/// different file for the same tree.
final _comparesGoldens = Platform.isLinux;

void _sheetTest({
  required String name,
  required String suffix,
  required double height,
  required Locale locale,
  required Brightness brightness,
  required double textScale,
  required Widget Function(double height) build,
}) {
  testWidgets('$name $suffix${_comparesGoldens ? '' : ' (layout only)'}', (tester) async {
    await _pumpSheet(
      tester,
      build(height),
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      height: height,
    );
    if (_comparesGoldens) {
      await expectLater(find.byKey(_goldenKey), matchesGoldenFile('goldens/${name}_$suffix.png'));
    } else {
      expect(tester.takeException(), isNull);
    }
  });
}

/// The measured sheet heights at text scale 1.0, 1.3 and 2.0.
final class _Heights {
  const _Heights({
    required this.overview,
    required this.foundations,
    required this.controls,
    required this.data,
    required this.states,
    required this.document,
  });

  final double overview;
  final double foundations;
  final double controls;
  final double data;
  final double states;
  final double document;
}

Future<void> _pumpSheet(
  WidgetTester tester,
  Widget sheet, {
  required Locale locale,
  required Brightness brightness,
  required double textScale,
  required double height,
}) async {
  await pumpBkd(
    tester,
    sheet,
    locale: locale,
    brightness: brightness,
    textScale: textScale,
    disableAnimations: true,
    size: Size(390, height),
  );
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Loads the real Material icon font; the test runner otherwise substitutes
/// Ahem and every icon in the goldens is a box.
///
/// The font is a copy of the one the SDK ships, kept under `test/assets` on
/// purpose: the Linux SDK cache does not always carry `artifacts/material_fonts`
/// (CI failed the whole sheet on that), and a font found by walking the SDK
/// directories makes the goldens depend on which host renders them. It is
/// test-only, so it never reaches the app bundle, and its licence sits beside
/// it.
Future<void> _loadMaterialIcons() async {
  final file = File('test/assets/materialicons-regular.otf');
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}

/// The sample copy of the golden sheets.
///
/// An Arabic golden full of English labels only proves that the widgets mirror;
/// it does not exercise Arabic shaping, the wider string widths or the bidi
/// handling of numbers. The sheets therefore carry both languages.
final class _Copy {
  const _Copy._(this.isArabic);

  factory _Copy.of(BuildContext context) =>
      _Copy._(Localizations.localeOf(context).languageCode == 'ar');

  final bool isArabic;

  String _pick(String en, String ar) => isArabic ? ar : en;

  String get brandTagline => _pick('Retail operations', 'إدارة التجزئة');

  String toneName(BkdTone tone) => switch (tone) {
    BkdTone.neutral => _pick('Neutral', 'محايد'),
    BkdTone.info => _pick('Info', 'معلومات'),
    BkdTone.success => _pick('Success', 'نجاح'),
    BkdTone.warning => _pick('Warning', 'تحذير'),
    BkdTone.danger => _pick('Danger', 'خطر'),
    BkdTone.processing => _pick('Processing', 'معالجة'),
  };

  String get overview => _pick('Overview', 'نظرة عامة');
  String get greeting => _pick('Good morning, Omar', 'صباح الخير، عمر');
  String get today => _pick('Monday, 1 December 2026', 'الاثنين، 1 كانون الأول 2026');
  String get salesThisMonth => _pick('Sales this month', 'مبيعات هذا الشهر');
  String get monthDelta => _pick('+12.4% vs last month', '+12.4% عن الشهر الماضي');
  String get lastSevenDays => _pick('Last 7 days', 'آخر 7 أيام');
  String get todayInvoices => _pick('Invoices today', 'فواتير اليوم');
  String get avgInvoice => _pick('Average invoice', 'متوسط الفاتورة');
  String get recentInvoices => _pick('Recent invoices', 'آخر الفواتير');
  String get viewAll => _pick('View all', 'عرض الكل');
  String get newInvoice => _pick('New invoice', 'فاتورة جديدة');
  String get avatar => _pick('O', 'ع');
  String get cashInvoice => _pick('Cash · INV-000123', 'نقدي · INV-000123');
  String get creditInvoice => _pick('Credit · INV-000122', 'آجل · INV-000122');
  String get returnInvoice => _pick('Return · INV-000124', 'مرتجع · INV-000124');
  String get paid => _pick('Paid', 'مدفوع');
  String get due => _pick('Due', 'مستحق');
  String get refunded => _pick('Refunded', 'مرتجع');

  String get foundations => _pick('Foundations', 'الأساسيات');
  String get tones => _pick('Semantic tones', 'الألوان الدلالية');
  String get typeScale => _pick('Type scale', 'مقياس الخط');
  String get displaySample => _pick('Create invoice', 'إنشاء فاتورة');
  String get titleSample => _pick('Al Noor Trading', 'شركة النور للتجارة');
  String get bodySample => _pick('1,250,000.00 SYP', '1,250,000.00 ل.س');
  String get labelSample => _pick('Processing', 'قيد المعالجة');
  String get spacing => _pick('Spacing', 'التباعد');
  String get radii => _pick('Radii', 'الاستدارة');
  String get buttons => _pick('Buttons', 'الأزرار');
  String get primary => _pick('Primary', 'أساسي');
  String get secondary => _pick('Secondary', 'ثانوي');
  String get destructive => _pick('Delete', 'حذف');
  String get withIcon => _pick('With icon', 'مع أيقونة');
  String get loading => _pick('Loading', 'جارٍ');
  String get submitOnce => _pick('Submit once', 'إرسال مرة واحدة');

  String get controls => _pick('Controls', 'عناصر الإدخال');
  String get customerName => _pick('Customer name', 'اسم العميل');
  String get customerHint => _pick('Al Noor Trading', 'شركة النور للتجارة');
  String get unitPrice => _pick('Unit price', 'سعر الوحدة');
  String get quantity => _pick('Quantity', 'الكمية');
  String get notes => _pick('Notes', 'ملاحظات');
  String get optional => _pick('Optional', 'اختياري');
  String get list => _pick('List', 'قائمة');
  String get grid => _pick('Grid', 'شبكة');
  String get badges => _pick('Badges', 'الشارات');
  String get newBadge => _pick('New', 'جديد');
  String get inStock => _pick('12 in stock', '12 في المخزون');
  String get lowStock => _pick('Low stock', 'مخزون منخفض');

  String get dataDisplay => _pick('Invoice', 'فاتورة');
  String get summary => _pick('Summary', 'الملخص');
  String get updated => _pick('Updated 09:30', 'حُدّث 09:30');
  String get dateLabel => _pick('Date', 'التاريخ');
  String get customer => _pick('Al Noor Trading', 'شركة النور للتجارة');
  String get customerSince => _pick('Customer since 2024', 'عميل منذ 2024');
  String get stockItem => _pick('Stock item', 'صنف مخزون');
  String get low => _pick('Low', 'منخفض');
  String get subtotal => _pick('Subtotal', 'المجموع الفرعي');
  String get discount => _pick('Discount', 'الخصم');
  String get total => _pick('Total', 'الإجمالي');
  String get cement => _pick('Cement 50 kg', 'إسمنت 50 كغ');
  String get steel => _pick('Steel bars 10 mm', 'حديد 10 مم');
  String get paint => _pick('White paint 20 L', 'دهان أبيض 20 ل');
  String get processing => _pick('Processing', 'قيد المعالجة');
  String get timeline => _pick('Timeline', 'المسار');
  String get created => _pick('Created', 'أُنشئ');
  String get confirmed => _pick('Confirmed', 'مؤكد');
  String get waitingWarehouse => _pick('Waiting for the warehouse', 'بانتظار المستودع');
  String get completed => _pick('Completed', 'مكتمل');
  String get processingBanner => _pick(
    'The document is still processing. You can leave this screen.',
    'المستند قيد المعالجة. يمكنك مغادرة هذه الشاشة.',
  );

  String get states => _pick('States', 'الحالات');
  String get noOrders => _pick('No orders match this filter.', 'لا توجد طلبات مطابقة لهذا الفلتر.');
  String get serverError => _pick('The server did not answer.', 'لم يستجب الخادم.');
  String get skeleton => _pick('Skeleton', 'هياكل التحميل');
  String get staleData => _pick('Stale data', 'بيانات قديمة');
  String get cachedValue => _pick('Cached value', 'قيمة مخزنة');
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.height, required this.title, required this.children});

  final double height;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final copy = _Copy.of(context);

    return RepaintBoundary(
      key: _goldenKey,
      child: SizedBox(
        width: 390,
        height: height,
        // A scroll view instead of a bare column: a sheet that outgrows its
        // height crops in the golden rather than failing every matrix cell with
        // a RenderFlex overflow.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: ColoredBox(
            color: scheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: Column(
                key: _contentKey,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BkdBrandMark(size: 28, tagline: copy.brandTagline),
                      const Spacer(),
                      Text(
                        title,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap([this.height = BkdSpacing.sm]);
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The overview sheet: what a store manager sees when the app opens.
// ---------------------------------------------------------------------------

class _DashboardSheet extends StatelessWidget {
  const _DashboardSheet({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final copy = _Copy.of(context);

    return _Sheet(
      height: height,
      title: copy.overview,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(copy.greeting, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    copy.today,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Text(copy.avatar, style: theme.textTheme.titleSmall),
            ),
          ],
        ),
        const _Gap(),
        _SalesHero(copy: copy),
        const _Gap(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BkdStatCard(
                label: copy.todayInvoices,
                value: '32',
                icon: Icons.receipt_long,
                deltaLabel: '+4',
                trend: BkdTrend.up,
              ),
            ),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(
              child: BkdStatCard(
                label: copy.avgInvoice,
                value: '42,500',
                unit: 'SYP',
                icon: Icons.payments_outlined,
                deltaLabel: '+2.1%',
                trend: BkdTrend.up,
              ),
            ),
          ],
        ),
        const _Gap(),
        BkdSectionHeader(
          title: copy.recentInvoices,
          action: Text(
            copy.viewAll,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        BkdCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _InvoiceRow(
                initial: copy.avatar,
                customer: copy.customer,
                document: copy.cashInvoice,
                amount: '42,500.00',
                status: copy.paid,
                tone: BkdTone.success,
              ),
              const Divider(),
              _InvoiceRow(
                initial: copy.avatar,
                customer: copy.customer,
                document: copy.creditInvoice,
                amount: '8,900.00',
                status: copy.due,
                tone: BkdTone.warning,
              ),
              const Divider(),
              _InvoiceRow(
                initial: copy.avatar,
                customer: copy.customer,
                document: copy.returnInvoice,
                amount: '-1,250.00',
                status: copy.refunded,
                tone: BkdTone.danger,
              ),
            ],
          ),
        ),
        const _Gap(BkdSpacing.md),
        BkdButton(label: copy.newInvoice, icon: Icons.add, expand: true, onPressed: () {}),
      ],
    );
  }
}

class _SalesHero extends StatelessWidget {
  const _SalesHero({required this.copy});

  final _Copy copy;

  static const _bars = [0.34, 0.52, 0.46, 0.63, 0.58, 0.8, 0.96];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final styles = BkdTextStyles.of(context);
    final onHero = scheme.onPrimary.withValues(alpha: 0.82);

    return Container(
      padding: const EdgeInsets.all(BkdSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.32)!],
        ),
        borderRadius: BkdRadii.lgAll,
        boxShadow: BkdShadows.floating(theme.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  copy.salesThisMonth,
                  style: theme.textTheme.labelMedium?.copyWith(color: onHero),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.xs, vertical: 3),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  copy.monthDelta,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          Row(
            textBaseline: TextBaseline.alphabetic,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            children: [
              // The hero figure is a display amount, not body copy: at 2.0×
              // text it scales down to the card width instead of pushing the
              // currency code off the edge.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '1,250,000.00',
                    style: styles.numericLarge.copyWith(color: scheme.onPrimary, fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: BkdSpacing.xxs),
              Text('SYP', style: theme.textTheme.labelMedium?.copyWith(color: onHero)),
            ],
          ),
          const SizedBox(height: BkdSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Bars(values: _bars, color: scheme.onPrimary),
              const SizedBox(width: BkdSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(bottom: BkdSpacing.xxs),
                child: Text(
                  copy.lastSevenDays,
                  style: theme.textTheme.labelSmall?.copyWith(color: onHero),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < values.length; index++)
            Container(
              width: 14,
              height: 44 * values[index],
              margin: EdgeInsets.only(left: index == 0 ? 0 : 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.35 + (0.5 * values[index])),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.initial,
    required this.customer,
    required this.document,
    required this.amount,
    required this.status,
    required this.tone,
  });

  final String initial;
  final String customer;
  final String document;
  final String amount;
  final String status;
  final BkdTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(initial, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(width: BkdSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  document,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: BkdSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BkdAmount(
                value: amount,
                direction: amount.startsWith('-')
                    ? BkdAmountDirection.negative
                    : BkdAmountDirection.neutral,
              ),
              const SizedBox(height: 2),
              BkdStatusChip(label: status, tone: tone),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Foundations.
// ---------------------------------------------------------------------------

class _FoundationsSheet extends StatelessWidget {
  const _FoundationsSheet({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final styles = BkdTextStyles.of(context);
    final copy = _Copy.of(context);

    return _Sheet(
      height: height,
      title: copy.foundations,
      children: [
        _Label(copy.tones),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          children: [for (final tone in BkdTone.values) _ToneSwatch(tone: tone)],
        ),
        const _Gap(),
        _Label(copy.typeScale),
        _TypeRow(
          label: 'Display 24',
          child: Text(copy.displaySample, style: theme.textTheme.displaySmall),
        ),
        _TypeRow(
          label: 'Title 20',
          child: Text(copy.titleSample, style: theme.textTheme.titleLarge),
        ),
        _TypeRow(
          label: 'Body 16',
          child: Text(copy.bodySample, style: theme.textTheme.bodyLarge),
        ),
        _TypeRow(
          label: 'Numeric 16',
          child: Text(copy.bodySample, style: styles.numericMedium),
        ),
        _TypeRow(
          label: 'Label 12',
          child: Text(copy.labelSample, style: theme.textTheme.labelMedium),
        ),
        const _Gap(BkdSpacing.md),
        _Label(copy.spacing),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final step in [
              ('4', BkdSpacing.xxs, scheme.onSurfaceVariant),
              ('8', BkdSpacing.xs, scheme.primary),
              ('12', BkdSpacing.sm, scheme.primary),
              ('16', BkdSpacing.md, scheme.primary),
              ('24', BkdSpacing.lg, scheme.primary),
              ('32', BkdSpacing.xl, scheme.primary),
            ])
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: step.$2,
                      height: 24,
                      decoration: BoxDecoration(color: step.$3, borderRadius: BkdRadii.smAll),
                    ),
                    const SizedBox(height: BkdSpacing.xxs),
                    Text(
                      step.$1,
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const _Gap(BkdSpacing.md),
        _Label(copy.radii),
        Row(
          children: [
            for (final radius in [BkdRadii.sm, BkdRadii.md, BkdRadii.lg])
              Container(
                width: 48,
                height: 32,
                margin: const EdgeInsets.only(right: BkdSpacing.xs),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: scheme.outlineVariant),
                ),
              ),
          ],
        ),
        const _Gap(BkdSpacing.md),
        _Label(copy.buttons),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            BkdButton(label: copy.primary, onPressed: () {}),
            BkdButton(label: copy.secondary, variant: BkdButtonVariant.secondary, onPressed: () {}),
            BkdButton(
              label: copy.destructive,
              variant: BkdButtonVariant.destructive,
              onPressed: () {},
            ),
            BkdButton(label: copy.withIcon, icon: Icons.add, onPressed: () {}),
            BkdButton(label: copy.loading, loading: true),
            BkdIdempotentButton(label: copy.submitOnce, onPressed: () async {}),
          ],
        ),
      ],
    );
  }
}

class _ToneSwatch extends StatelessWidget {
  const _ToneSwatch({required this.tone});

  final BkdTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BkdColors.of(context).tone(tone, theme.colorScheme);

    return Container(
      width: 88,
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.xs, vertical: BkdSpacing.xs),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BkdRadii.mdAll,
        border: Border.all(color: colors.border.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: colors.foreground, shape: BoxShape.circle),
          ),
          const SizedBox(height: BkdSpacing.xs),
          Text(
            _Copy.of(context).toneName(tone),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Controls.
// ---------------------------------------------------------------------------

class _ControlsSheet extends StatelessWidget {
  const _ControlsSheet({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final copy = _Copy.of(context);
    return _Sheet(
      height: height,
      title: copy.controls,
      children: [
        BkdTextField(label: copy.customerName, hint: copy.customerHint),
        const _Gap(),
        Row(
          children: [
            Expanded(
              child: BkdNumericField(label: copy.unitPrice, suffixText: 'SYP'),
            ),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(
              child: BkdNumericField(label: copy.quantity, kind: BkdNumericKind.quantity),
            ),
          ],
        ),
        const _Gap(),
        BkdTextField(label: copy.notes, hint: copy.optional, maxLines: 2, minLines: 2),
        const _Gap(BkdSpacing.md),
        const BkdSearchBar(),
        const _Gap(),
        BkdCurrencySwitch(currencies: const ['SYP', 'USD'], selected: 'SYP', onChanged: (_) {}),
        const _Gap(),
        BkdSegmentedSwitch<String>(
          segments: [
            BkdSegment(value: 'list', label: copy.list, icon: Icons.view_list),
            BkdSegment(value: 'grid', label: copy.grid, icon: Icons.grid_view),
          ],
          selected: 'list',
          onChanged: (_) {},
        ),
        const _Gap(BkdSpacing.md),
        _Label(copy.badges),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xs,
          children: [
            BkdBadge(label: copy.newBadge, tone: BkdTone.info),
            BkdBadge(label: copy.inStock, tone: BkdTone.success, icon: Icons.inventory_2_outlined),
            BkdBadge(label: copy.lowStock, tone: BkdTone.warning, icon: Icons.warning_amber),
            BkdBadge(label: copy.refunded, tone: BkdTone.danger),
            const BkdCountBadge(count: 3),
            const BkdCountBadge(count: 120),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Data display: an invoice, laid out like the document the user will hold.
// ---------------------------------------------------------------------------

class _DataSheet extends StatelessWidget {
  const _DataSheet({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final copy = _Copy.of(context);

    return _Sheet(
      height: height,
      title: copy.dataDisplay,
      children: [
        BkdDocumentHeader(
          number: 'INV-2026-000123',
          title: copy.customer,
          status: BkdDocumentStatus.processing,
          statusLabel: copy.processing,
          version: 3,
          trailing: const BkdBadge(label: 'SYP', tone: BkdTone.neutral),
        ),
        const _Gap(),
        BkdCard(
          child: Column(
            children: [
              BkdKeyValueRow(label: copy.customer, value: copy.customerSince),
              BkdKeyValueRow(label: copy.dateLabel, value: isolateLtr('01/12/2026')),
              const Divider(height: BkdSpacing.lg),
              BkdKeyValueRow(label: copy.subtotal, value: isolateLtr('138,000.00')),
              BkdKeyValueRow(label: copy.discount, value: isolateLtr('-3,000.00')),
              const Divider(height: BkdSpacing.lg),
              BkdKeyValueRow(label: copy.total, value: isolateLtr('135,000.00'), emphasized: true),
            ],
          ),
        ),
        const _Gap(),
        BkdCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _LineItem(
                title: copy.cement,
                detail: isolateLtr('10 × 12,000.00'),
                amount: '120,000.00',
              ),
              const Divider(),
              _LineItem(title: copy.steel, detail: isolateLtr('2 × 9,000.00'), amount: '18,000.00'),
              const Divider(),
              BkdListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: copy.stockItem,
                subtitle: copy.inStock,
                trailing: BkdBadge(label: copy.low, tone: BkdTone.warning),
              ),
            ],
          ),
        ),
        const _Gap(),
        BkdSectionHeader(title: copy.timeline, subtitle: isolateLtr(copy.updated)),
        BkdDocumentTimeline(
          steps: [
            BkdTimelineStep(
              label: copy.created,
              timestamp: isolateLtr('01/12/2026 09:10'),
              state: BkdTimelineStepState.done,
            ),
            BkdTimelineStep(
              label: copy.confirmed,
              timestamp: isolateLtr('01/12/2026 09:14'),
              state: BkdTimelineStepState.done,
            ),
            BkdTimelineStep(
              label: copy.processing,
              note: copy.waitingWarehouse,
              state: BkdTimelineStepState.current,
            ),
            BkdTimelineStep(label: copy.completed),
          ],
        ),
        const _Gap(),
        BkdCurrencyStrip(
          rates: [
            BkdCurrencyRate(code: 'USD', value: isolateLtr('15,000.000000')),
            BkdCurrencyRate(code: 'SYP', value: isolateLtr('1.000000')),
          ],
          updatedAtLabel: isolateLtr('09:30'),
        ),
        const _Gap(),
        BkdProcessingBanner(message: copy.processingBanner),
      ],
    );
  }
}

class _LineItem extends StatelessWidget {
  const _LineItem({required this.title, required this.detail, required this.amount});

  final String title;
  final String detail;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md, vertical: BkdSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: BkdSpacing.sm),
          BkdAmount(value: amount),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The document kit: the S0.4 components laid out as one document.
// ---------------------------------------------------------------------------

class _DocumentSheet extends StatelessWidget {
  const _DocumentSheet({required this.height});

  final double height;

  static final MoneyScale _scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );
  static final Rate _rate = Rate.parse('15000');
  static final UnitPrice _cementPrice = UnitPrice.parse('1250', 'SYP');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatter = const MoneyFormatter();
    final line = BkdDocumentLine(
      itemId: 'cement',
      label: l10n.document_kit_itemCement,
      quantity: Quantity.parse('2.5'),
      unitPrice: _cementPrice,
    );
    final total = formatter.format(line.total(_scale));

    return _Sheet(
      height: height,
      title: l10n.document_kit_title,
      children: [
        BkdDocumentHeader(
          number: 'INV-2026-000123',
          title: l10n.document_kit_customerName,
          status: BkdDocumentStatus.draft,
          statusLabel: l10n.document_kit_statusDraft,
          version: 4,
        ),
        const _Gap(),
        BkdCurrencyStrip(
          rates: [
            BkdCurrencyRate(code: 'USD', label: 'SYP / USD', value: formatter.formatRate(_rate)),
          ],
        ),
        const _Gap(),
        BkdTwoCurrencySection(
          scale: _scale,
          currency: 'SYP',
          total: line.total(_scale),
          rate: _rate,
          onChanged: (_) {},
        ),
        const _Gap(),
        BkdDocumentLineEditor(
          items: [
            BkdLineItem(id: 'cement', label: l10n.document_kit_itemCement, unitPrice: _cementPrice),
            BkdLineItem(
              id: 'steel',
              label: l10n.document_kit_itemSteel,
              unitPrice: UnitPrice.parse('900', 'SYP'),
            ),
          ],
          scale: _scale,
          currency: 'SYP',
          initialLine: line,
          onChanged: (_) {},
        ),
        const _Gap(),
        BkdCard(
          child: Column(
            children: [
              BkdKeyValueRow(label: l10n.document_lineTotal, value: total),
              const Divider(height: BkdSpacing.lg),
              BkdKeyValueRow(label: l10n.document_kit_total, value: total, emphasized: true),
            ],
          ),
        ),
        const _Gap(),
        BkdPendingSubmissionsTray(
          items: [
            BkdPendingSubmission(
              id: 'one',
              idempotencyKey: '0123456789abcdef0123456789abcdef',
              title: l10n.document_kit_pendingSample,
              subtitle: l10n.document_kit_pendingSubtitle,
              amountLabel: total,
              createdAt: DateTime.utc(2026, 12, 9, 9, 30),
            ),
            BkdPendingSubmission(
              id: 'two',
              idempotencyKey: 'fedcba9876543210fedcba9876543210',
              title: l10n.document_kit_pendingSample,
              subtitle: l10n.document_kit_pendingSubtitle,
              amountLabel: total,
              createdAt: DateTime.utc(2026, 12, 9, 9, 10),
              verified: true,
            ),
          ],
        ),
        const _Gap(),
        SizedBox(
          height: 470,
          child: BkdPagedList<String>(
            items: const ['INV-2026-000121', 'INV-2026-000120'],
            itemBuilder: (context, number) => BkdListTile(
              title: number,
              subtitle: l10n.document_kit_statusDraft,
              trailing: const Icon(Icons.chevron_right),
            ),
            searchHint: l10n.document_kit_search,
            onSearchChanged: (_) {},
            filters: [
              BkdFilterOption(id: 'draft', label: l10n.document_kit_statusDraft),
              BkdFilterOption(id: 'confirmed', label: l10n.document_kit_statusConfirmed),
            ],
            selectedFilters: const <String>{'draft'},
            onFiltersChanged: (_) {},
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// States.
// ---------------------------------------------------------------------------

class _StatesSheet extends StatelessWidget {
  const _StatesSheet({required this.height, required this.scale});

  final double height;

  /// The text scale of this golden; the state boxes grow with it, or the
  /// retry button is cut in half at 1.3×.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final copy = _Copy.of(context);
    final unit = scale;

    return _Sheet(
      height: height,
      title: copy.states,
      children: [
        SizedBox(
          height: 200 * unit,
          child: BkdEmptyState(message: copy.noOrders),
        ),
        SizedBox(
          height: 240 * unit,
          child: BkdErrorState(message: copy.serverError, supportCode: '8f14e45f', onRetry: _noop),
        ),
        SizedBox(
          height: 240 * unit,
          child: BkdOfflineState(onRetry: _noop),
        ),
        SizedBox(height: 190 * unit, child: const BkdForbiddenState()),
        _Label(copy.skeleton),
        const SizedBox(height: 170, child: BkdSkeletonList(itemCount: 3, itemHeight: 32)),
        const _Gap(),
        _Label(copy.staleData),
        SizedBox(
          height: 100,
          child: BkdAsyncView<String>(
            state: BkdAsyncData(copy.cachedValue, stale: true),
            builder: _text,
          ),
        ),
      ],
    );
  }
}

void _noop() {}

Widget _text(BuildContext context, String value) => BkdCard(child: Text(value));
