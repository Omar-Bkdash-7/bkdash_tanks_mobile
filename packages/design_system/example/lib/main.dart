import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() => runApp(const ProviderScope(child: GalleryApp()));

/// The gallery toggles the three axes a review needs: theme, locale and text
/// scale. It is deliberately a separate app so the components stay usable
/// without the customer or staff app.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('ar');
  double _textScale = 1.0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bkdash design system',
      debugShowCheckedModeBanner: false,
      theme: BkdTheme.light(),
      darkTheme: BkdTheme.dark(),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(_textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: _GalleryHome(
        themeMode: _themeMode,
        locale: _locale,
        textScale: _textScale,
        onToggleTheme: () => setState(() {
          _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }),
        onToggleLocale: () => setState(() {
          _locale = _locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
        }),
        onToggleTextScale: () => setState(() {
          _textScale = _textScale == 1.0 ? 1.3 : 1.0;
        }),
      ),
    );
  }
}

class _GalleryHome extends StatelessWidget {
  const _GalleryHome({
    required this.themeMode,
    required this.locale,
    required this.textScale,
    required this.onToggleTheme,
    required this.onToggleLocale,
    required this.onToggleTextScale,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final double textScale;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTextScale;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bkdash design system'),
        actions: [
          TextButton(
            onPressed: onToggleLocale,
            child: Text(locale.languageCode == 'ar' ? 'EN' : 'AR'),
          ),
          TextButton(onPressed: onToggleTextScale, child: Text(textScale == 1.0 ? '1.3×' : '1.0×')),
          IconButton(
            onPressed: onToggleTheme,
            tooltip: themeMode == ThemeMode.dark ? 'Light theme' : 'Dark theme',
            icon: Icon(themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: ListView(
        padding: BkdSpacing.page,
        children: const [
          _OverviewSection(),
          _ColourSection(),
          _ButtonSection(),
          _FieldSection(),
          _SearchSection(),
          _SegmentedSection(),
          _SurfaceSection(),
          _StatusSection(),
          _BadgeSection(),
          _DocumentSection(),
          _CurrencySection(),
          _ProcessingSection(),
          _StateSection(),
          _PagedSection(),
          _DialogSection(),
          _SnackbarSection(),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BkdSectionHeader(title: title),
        child,
        const SizedBox(height: BkdSpacing.lg),
      ],
    );
  }
}

class _OverviewSection extends StatelessWidget {
  const _OverviewSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Overview',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BkdBrandMark(tagline: 'Retail operations'),
          const SizedBox(height: BkdSpacing.md),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BkdStatCard(
                  label: 'Invoices today',
                  value: '32',
                  icon: Icons.receipt_long,
                  deltaLabel: '+4',
                  trend: BkdTrend.up,
                ),
              ),
              SizedBox(width: BkdSpacing.sm),
              Expanded(
                child: BkdStatCard(
                  label: 'Returned',
                  value: '1,250.00',
                  unit: 'SYP',
                  icon: Icons.undo,
                  deltaLabel: '-8.1%',
                  trend: BkdTrend.down,
                ),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          const BkdCard(
            child: Row(
              children: [
                Expanded(child: Text('Discount')),
                BkdAmount(
                  value: '-3,000.00',
                  currency: 'SYP',
                  direction: BkdAmountDirection.negative,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColourSection extends StatelessWidget {
  const _ColourSection();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Section(
      title: 'Colour roles',
      child: Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xs,
        children: [
          BkdStatusChip(label: 'neutral', tone: BkdTone.neutral),
          BkdStatusChip(label: 'info', tone: BkdTone.info),
          BkdStatusChip(label: 'success', tone: BkdTone.success),
          BkdStatusChip(label: 'warning', tone: BkdTone.warning),
          BkdStatusChip(label: 'danger', tone: BkdTone.danger),
          BkdStatusChip(label: 'processing', tone: BkdTone.processing),
          BkdStatusChip(label: 'money +', tone: BkdTone.success, icon: Icons.add),
          BkdStatusChip(label: 'money −', tone: BkdTone.danger, icon: Icons.remove),
          BkdStatusChip(label: 'primary', tone: BkdTone.info, icon: Icons.palette),
          BkdStatusChip(label: scheme.brightness.name, tone: BkdTone.neutral),
        ],
      ),
    );
  }
}

class _ButtonSection extends StatefulWidget {
  const _ButtonSection();

  @override
  State<_ButtonSection> createState() => _ButtonSectionState();
}

class _ButtonSectionState extends State<_ButtonSection> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Buttons',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xs,
            children: [
              BkdButton(label: 'Primary', onPressed: () {}),
              BkdButton(label: 'Secondary', variant: BkdButtonVariant.secondary, onPressed: () {}),
              BkdButton(
                label: 'Destructive',
                variant: BkdButtonVariant.destructive,
                onPressed: () {},
              ),
              BkdButton(label: 'With icon', icon: Icons.add, onPressed: () {}),
              BkdButton(
                label: 'Loading',
                loading: _loading,
                onPressed: () => setState(() => _loading = !_loading),
              ),
            ],
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdIdempotentButton(
            label: 'Submit once',
            completedLabel: 'Submitted',
            onPressed: () async {
              await Future<void>.delayed(const Duration(milliseconds: 700));
            },
          ),
        ],
      ),
    );
  }
}

class _FieldSection extends StatelessWidget {
  const _FieldSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Fields',
      child: Column(
        children: [
          const BkdTextField(label: 'Customer name', hint: 'e.g. Al Noor'),
          const SizedBox(height: BkdSpacing.sm),
          const BkdNumericField(label: 'Unit price', kind: BkdNumericKind.money, suffixText: 'SYP'),
          const SizedBox(height: BkdSpacing.sm),
          const BkdNumericField(label: 'Quantity', kind: BkdNumericKind.quantity),
          const SizedBox(height: BkdSpacing.sm),
          const BkdNumericField(label: 'Exchange rate', kind: BkdNumericKind.rate),
          const SizedBox(height: BkdSpacing.sm),
          const BkdTextField(label: 'Notes', hint: 'Optional', maxLines: 3, minLines: 2),
        ],
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Search',
      child: BkdSearchBar(onChanged: (value) {}, onSubmitted: (value) {}),
    );
  }
}

class _SegmentedSection extends StatefulWidget {
  const _SegmentedSection();

  @override
  State<_SegmentedSection> createState() => _SegmentedSectionState();
}

class _SegmentedSectionState extends State<_SegmentedSection> {
  String _currency = 'SYP';
  String _view = 'list';

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Segmented controls',
      child: Column(
        children: [
          BkdCurrencySwitch(
            currencies: const ['SYP', 'USD'],
            selected: _currency,
            onChanged: (value) => setState(() => _currency = value),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdSegmentedSwitch<String>(
            segments: const [
              BkdSegment(value: 'list', label: 'List', icon: Icons.view_list),
              BkdSegment(value: 'grid', label: 'Grid', icon: Icons.grid_view),
            ],
            selected: _view,
            onChanged: (value) => setState(() => _view = value),
          ),
        ],
      ),
    );
  }
}

class _SurfaceSection extends StatelessWidget {
  const _SurfaceSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Surfaces',
      child: Column(
        children: [
          BkdCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Card title'),
                const SizedBox(height: BkdSpacing.xs),
                const Text('A card holds a small group of related values.'),
                const SizedBox(height: BkdSpacing.sm),
                const BkdKeyValueRow(label: 'Subtotal', value: '1,250.00'),
                const BkdKeyValueRow(label: 'Discount', value: '−50.00'),
                const BkdKeyValueRow(label: 'Total', value: '1,200.00', emphasized: true),
              ],
            ),
          ),
          const SizedBox(height: BkdSpacing.sm),
          BkdCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                BkdListTile(
                  leading: const Icon(Icons.person_outline),
                  title: 'Al Noor Trading',
                  subtitle: 'Customer since 2024',
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(),
                BkdListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: 'Stock item',
                  subtitle: '12 in stock',
                  trailing: const BkdBadge(label: 'Low', tone: BkdTone.warning),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  const _StatusSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Status and timeline',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: BkdSpacing.xs,
            runSpacing: BkdSpacing.xs,
            children: [
              for (final status in BkdDocumentStatus.values)
                BkdStatusChip.forStatus(status, label: status.name),
            ],
          ),
          const SizedBox(height: BkdSpacing.md),
          const BkdDocumentTimeline(
            steps: [
              BkdTimelineStep(
                label: 'Created',
                timestamp: '01/12/2026 09:10',
                state: BkdTimelineStepState.done,
              ),
              BkdTimelineStep(
                label: 'Confirmed',
                timestamp: '01/12/2026 09:14',
                state: BkdTimelineStepState.done,
              ),
              BkdTimelineStep(
                label: 'Processing',
                timestamp: '01/12/2026 09:15',
                note: 'Waiting for the warehouse',
                state: BkdTimelineStepState.current,
              ),
              BkdTimelineStep(label: 'Completed'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeSection extends StatelessWidget {
  const _BadgeSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Badges',
      child: Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xs,
        children: const [
          BkdBadge(label: 'New', tone: BkdTone.info),
          BkdBadge(label: '12 in stock', tone: BkdTone.success, icon: Icons.inventory_2_outlined),
          BkdBadge(label: 'Low stock', tone: BkdTone.warning, icon: Icons.warning_amber),
          BkdCountBadge(count: 3),
          BkdCountBadge(count: 120),
        ],
      ),
    );
  }
}

class _DocumentSection extends StatelessWidget {
  const _DocumentSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Document header',
      child: BkdDocumentHeader(
        number: 'INV-2026-000123',
        title: 'Al Noor Trading',
        status: BkdDocumentStatus.processing,
        statusLabel: 'Processing',
        version: 3,
        trailing: const BkdBadge(label: 'SYP', tone: BkdTone.neutral),
      ),
    );
  }
}

class _CurrencySection extends StatelessWidget {
  const _CurrencySection();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Currency strip',
      child: BkdCurrencyStrip(
        rates: [
          BkdCurrencyRate(code: 'USD', value: '15,000.000000'),
          BkdCurrencyRate(code: 'SYP', value: '1.000000'),
        ],
        updatedAtLabel: '09:30',
      ),
    );
  }
}

class _ProcessingSection extends StatelessWidget {
  const _ProcessingSection();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Processing banner',
      child: BkdProcessingBanner(
        message: 'The document is still processing. You can leave this screen.',
      ),
    );
  }
}

class _StateSection extends StatelessWidget {
  const _StateSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Async states',
      child: Column(
        children: [
          const SizedBox(
            height: 220,
            child: BkdEmptyState(message: 'No orders match this filter.'),
          ),
          const SizedBox(
            height: 220,
            child: BkdErrorState(
              message: 'The server did not answer.',
              supportCode: '8f14e45f',
              onRetry: _noop,
            ),
          ),
          const SizedBox(height: 220, child: BkdOfflineState(onRetry: _noop)),
          const SizedBox(height: 220, child: BkdForbiddenState()),
          const SizedBox(height: 180, child: BkdSkeletonList(itemCount: 3)),
          SizedBox(
            height: 140,
            child: BkdAsyncView<String>(
              state: const BkdAsyncData('Loaded value'),
              builder: (context, value) => BkdCard(child: Text(value)),
            ),
          ),
        ],
      ),
    );
  }

  static void _noop() {}
}

class _PagedSection extends StatelessWidget {
  const _PagedSection();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Paged list',
      child: SizedBox(height: 320, child: _PagedDemo()),
    );
  }
}

class _PagedDemo extends StatefulWidget {
  const _PagedDemo();

  @override
  State<_PagedDemo> createState() => _PagedDemoState();
}

class _PagedDemoState extends State<_PagedDemo> {
  final List<int> _items = List<int>.generate(8, (index) => index + 1);
  bool _loading = false;
  bool _hasMore = true;

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      final start = _items.length + 1;
      _items.addAll(List<int>.generate(4, (index) => start + index));
      _hasMore = _items.length < 20;
      _loading = false;
    });
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(List<int>.generate(8, (index) => index + 1));
      _hasMore = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BkdPagedList<int>(
      items: _items,
      hasMore: _hasMore,
      loadingMore: _loading,
      onLoadMore: _loadMore,
      onRefresh: _refresh,
      separator: const Divider(),
      itemBuilder: (context, item) => BkdListTile(
        title: 'Order #$item',
        subtitle: 'Tap to open',
        trailing: const Icon(Icons.chevron_right),
        onTap: () {},
      ),
    );
  }
}

class _DialogSection extends StatelessWidget {
  const _DialogSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Dialogs and sheets',
      child: Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xs,
        children: [
          BkdButton(
            label: 'Reason dialog',
            variant: BkdButtonVariant.destructive,
            onPressed: () async {
              final reason = await showBkdReasonDialog(
                context: context,
                title: 'Cancel order',
                message: 'The customer will see the reason.',
                confirmLabel: 'Cancel order',
              );
              if (reason != null && context.mounted) {
                BkdSnackBars.info(context, reason);
              }
            },
          ),
          BkdButton(
            label: 'Bottom sheet',
            variant: BkdButtonVariant.secondary,
            onPressed: () async {
              await showBkdBottomSheet<void>(
                context: context,
                builder: (context) => const Padding(
                  padding: BkdSpacing.card,
                  child: Text('A bottom sheet with the theme applied.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SnackbarSection extends StatelessWidget {
  const _SnackbarSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Snackbars',
      child: Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xs,
        children: [
          BkdButton(label: 'Success', onPressed: () => BkdSnackBars.success(context, 'Saved')),
          BkdButton(
            label: 'Error',
            variant: BkdButtonVariant.destructive,
            onPressed: () => BkdSnackBars.error(context, 'Could not save'),
          ),
          BkdButton(
            label: 'Error + retry',
            variant: BkdButtonVariant.destructive,
            onPressed: () => BkdSnackBars.error(
              context,
              'Could not save',
              onRetry: () => BkdSnackBars.info(context, 'Retrying'),
            ),
          ),
        ],
      ),
    );
  }
}
