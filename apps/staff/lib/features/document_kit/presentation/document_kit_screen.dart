import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../pending/application/pending_submissions_controller.dart';

/// One editable line slot of the sample; the id keeps its editor state stable
/// when an earlier line is removed.
final class _KitLine {
  _KitLine(this.id);

  final int id;
  BkdDocumentLine? value;
}

/// A recent invoice in the sample paged list.
final class _KitDocument {
  const _KitDocument(this.number, {required this.confirmed});

  final String number;
  final bool confirmed;
}

/// The S0.4 sample screen: every document component in one place.
///
/// The document tab composes the scaffold, the saga banner, the currency strip
/// and section, the line editor, the totals, the idempotent confirm, the
/// conflict sheet, the reason dialog and the pending tray. The lists tab shows
/// the paged list with search, filters and its empty state. The money is demo
/// data; the components are the real ones.
class DocumentKitScreen extends ConsumerStatefulWidget {
  const DocumentKitScreen({super.key});

  @override
  ConsumerState<DocumentKitScreen> createState() => _DocumentKitScreenState();
}

class _DocumentKitScreenState extends ConsumerState<DocumentKitScreen> {
  static final MoneyScale _scale = MoneyScale(
    baseCurrency: 'SYP',
    baseDecimals: 0,
    secondaryCurrency: 'USD',
    secondaryDecimals: 2,
  );

  late final List<BkdLineItem> _items = <BkdLineItem>[
    BkdLineItem(
      id: 'cement',
      label: AppLocalizations.of(context).document_kit_itemCement,
      unitPrice: UnitPrice.parse('1250', 'SYP'),
    ),
    BkdLineItem(
      id: 'steel',
      label: AppLocalizations.of(context).document_kit_itemSteel,
      unitPrice: UnitPrice.parse('900', 'SYP'),
    ),
  ];

  final List<_KitLine> _lines = <_KitLine>[_KitLine(0)];
  int _nextLineId = 1;

  String _currency = 'SYP';
  Rate _rate = Rate.parse('15000');
  int _sagaChecks = 0;
  bool _sagaDone = false;
  int _confirmAttempts = 0;
  String? _checkingPendingId;
  String _query = '';
  Set<String> _filters = <String>{};

  final List<_KitDocument> _documents = const <_KitDocument>[
    _KitDocument('INV-2026-000121', confirmed: false),
    _KitDocument('INV-2026-000120', confirmed: true),
    _KitDocument('INV-2026-000119', confirmed: true),
    _KitDocument('INV-2026-000118', confirmed: false),
  ];

  late final SagaPollController _saga = SagaPollController(check: _checkSaga);
  final BkdIdempotentIntent _intent = BkdIdempotentIntent();

  @override
  void initState() {
    super.initState();
    _saga.start();
  }

  @override
  void dispose() {
    _saga.dispose();
    super.dispose();
  }

  Future<bool> _checkSaga() async {
    _sagaChecks++;
    return _sagaDone || _sagaChecks >= 3;
  }

  Future<void> _finishSaga() async {
    _sagaDone = true;
    await _saga.refreshNow();
  }

  Money get _lineTotal {
    return documentTotals('SYP', <Money>[
      for (final line in _lines)
        if (line.value != null) line.value!.total(_scale),
    ], scale: _scale);
  }

  /// The demo amount of the two-currency section, in its selected currency.
  Money get _currencyTotal {
    final base = Money.parse('1250000', 'SYP', _scale);
    if (_currency == 'SYP') return base;
    // The inverse of `toBase`: the same one-rounding-at-the-target rule, reused
    // through the settle conversion rather than a second arithmetic path.
    return convertSettle(base, Rate.parse('1'), 'USD', _rate, _scale);
  }

  Future<void> _trackConfirm(String key) async {
    final l10n = AppLocalizations.of(context);
    final formatter = const MoneyFormatter();
    await ref
        .read(pendingSubmissionsProvider.notifier)
        .track(
          BkdPendingSubmission(
            id: 'kit-confirm',
            idempotencyKey: key,
            title: l10n.document_kit_pendingSample,
            subtitle: l10n.document_kit_pendingSubtitle,
            amountLabel: formatter.format(_lineTotal),
            createdAt: ref.read(clockProvider).now(),
          ),
        );
  }

  Future<void> _confirm(String key) async {
    _confirmAttempts++;
    if (_confirmAttempts == 1) {
      // A timeout is exactly the case the key exists for: the request may have
      // reached the server, so the next attempt has to carry the same key.
      throw StateError('simulated timeout');
    }
    await ref.read(pendingSubmissionsProvider.notifier).remove('kit-confirm');
  }

  Future<void> _checkPending(BkdPendingSubmission submission) async {
    setState(() => _checkingPendingId = submission.id);
    // The document feature provides the real status endpoint; the sample waits
    // and then reports the posting resolved so the whole tray flow is visible.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    await ref.read(pendingSubmissionsProvider.notifier).markVerified(submission.id);
    if (mounted) setState(() => _checkingPendingId = null);
  }

  Future<void> _retryPending(BkdPendingSubmission submission) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    await ref.read(pendingSubmissionsProvider.notifier).markVerified(submission.id);
  }

  Future<void> _showConflict() async {
    final l10n = AppLocalizations.of(context);
    await showBkdVersionConflictSheet(
      context: context,
      conflict: BkdVersionConflict(
        serverVersion: 5,
        localVersion: 4,
        changedBy: 'Sara',
        changedAtLabel: '09/12/2026 09:30',
        reapplicableEdits: <String>[l10n.document_kit_customerName],
        droppedEdits: <String>[l10n.document_kit_itemSteel],
      ),
    );
  }

  Future<void> _void() async {
    final l10n = AppLocalizations.of(context);
    final reason = await showBkdReasonDialog(
      context: context,
      title: l10n.document_kit_void,
      confirmLabel: l10n.document_kit_void,
      hintText: l10n.document_kit_voidReason,
    );
    if (reason == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.document_kit_voided)));
  }

  void _addLine() {
    setState(() => _lines.add(_KitLine(_nextLineId++)));
  }

  void _removeLine(_KitLine line) {
    setState(() => _lines.remove(line));
  }

  List<_KitDocument> get _visibleDocuments {
    final query = _query.trim().toLowerCase();
    return _documents.where((document) {
      if (query.isNotEmpty && !document.number.toLowerCase().contains(query)) {
        return false;
      }
      if (_filters.isEmpty) return true;
      return _filters.contains(document.confirmed ? 'confirmed' : 'draft');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.document_kit_title),
          bottom: TabBar(
            tabs: <Tab>[
              Tab(text: l10n.document_kit_tabDocument),
              Tab(text: l10n.document_kit_tabLists),
            ],
          ),
        ),
        body: TabBarView(children: <Widget>[_documentTab(l10n), _listsTab(l10n)]),
      ),
    );
  }

  Widget _documentTab(AppLocalizations l10n) {
    final formatter = const MoneyFormatter();
    final pending = ref.watch(pendingSubmissionsProvider);

    return BkdDocumentScaffold(
      number: 'INV-2026-000123',
      status: BkdDocumentStatus.draft,
      statusLabel: l10n.document_kit_statusDraft,
      version: 4,
      banner: BkdProcessingBanner.saga(controller: _saga),
      currencyStrip: BkdCurrencyStrip(
        rates: <BkdCurrencyRate>[
          BkdCurrencyRate(code: 'USD', label: 'SYP / USD', value: formatter.formatRate(_rate)),
        ],
      ),
      sections: <Widget>[
        BkdCard(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(l10n.document_kit_intro, style: Theme.of(context).textTheme.bodyMedium),
              ),
              TextButton(onPressed: _finishSaga, child: Text(l10n.document_kit_finish)),
            ],
          ),
        ),
        BkdTwoCurrencySection(
          scale: _scale,
          currency: _currency,
          total: _currencyTotal,
          rate: _rate,
          onChanged: (change) {
            setState(() {
              _currency = change.currency;
              _rate = change.rate;
            });
          },
        ),
        BkdPendingSubmissionsTray(
          items: pending,
          checkingId: _checkingPendingId,
          onCheck: _checkPending,
          onRetry: _retryPending,
          onDiscard: (submission) =>
              ref.read(pendingSubmissionsProvider.notifier).remove(submission.id),
        ),
      ],
      lines: <Widget>[
        for (final line in _lines)
          BkdDocumentLineEditor(
            key: ValueKey<int>(line.id),
            items: _items,
            scale: _scale,
            currency: 'SYP',
            initialLine: line.value,
            onChanged: (value) => setState(() => line.value = value),
            onRemove: _lines.length == 1 ? null : () => _removeLine(line),
          ),
      ],
      onAddLine: _addLine,
      totals: <BkdDocumentTotal>[
        BkdDocumentTotal(
          label: l10n.document_kit_total,
          value: formatter.format(_lineTotal),
          emphasized: true,
        ),
      ],
      actions: <Widget>[
        BkdIdempotentButton(
          label: l10n.document_kit_confirm,
          completedLabel: l10n.document_kit_confirmed,
          intent: _intent,
          onAttempt: _trackConfirm,
          onSubmit: _confirm,
          onError: (_) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.document_kit_timeout)));
          },
        ),
        OutlinedButton(onPressed: _showConflict, child: Text(l10n.document_kit_showConflict)),
        TextButton(onPressed: _void, child: Text(l10n.document_kit_void)),
      ],
    );
  }

  void _showDocument(BuildContext context, AppLocalizations l10n, _KitDocument document) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BkdSpacing.lg,
            BkdSpacing.xs,
            BkdSpacing.lg,
            BkdSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(document.number, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                document.confirmed
                    ? l10n.document_kit_statusConfirmed
                    : l10n.document_kit_statusDraft,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listsTab(AppLocalizations l10n) {
    final matches = _visibleDocuments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BkdSpacing.md,
            BkdSpacing.md,
            BkdSpacing.md,
            BkdSpacing.xs,
          ),
          child: Text(l10n.document_kit_recent, style: Theme.of(context).textTheme.titleMedium),
        ),
        Expanded(
          child: BkdPagedList<_KitDocument>(
            items: matches,
            itemBuilder: (context, document) => BkdCard(
              padding: EdgeInsets.zero,
              child: BkdListTile(
                leading: Icon(document.confirmed ? Icons.task_alt : Icons.edit_note),
                title: document.number,
                subtitle: document.confirmed
                    ? l10n.document_kit_statusConfirmed
                    : l10n.document_kit_statusDraft,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDocument(context, l10n, document),
              ),
            ),
            searchHint: l10n.document_kit_search,
            onSearchChanged: (value) => setState(() => _query = value),
            filters: <BkdFilterOption>[
              BkdFilterOption(id: 'draft', label: l10n.document_kit_statusDraft),
              BkdFilterOption(id: 'confirmed', label: l10n.document_kit_statusConfirmed),
            ],
            selectedFilters: _filters,
            onFiltersChanged: (next) =>
                setState(() => _filters = next.length <= 1 ? next : <String>{next.last}),
            empty: Center(
              child: Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: Text(l10n.document_lineNoResults),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
