import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/workers_controller.dart';
import '../domain/worker.dart';

/// Lets the user search and choose one worker, or returns null when dismissed.
Future<Worker?> showWorkerPicker(BuildContext context, {String? selectedId}) {
  return showModalBottomSheet<Worker>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _WorkerPickerSheet(selectedId: selectedId),
  );
}

final class _WorkerPickerSheet extends ConsumerStatefulWidget {
  const _WorkerPickerSheet({this.selectedId});

  final String? selectedId;

  @override
  ConsumerState<_WorkerPickerSheet> createState() => _WorkerPickerSheetState();
}

class _WorkerPickerSheetState extends ConsumerState<_WorkerPickerSheet> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  List<Worker> _workers = const <Worker>[];
  AppFailure? _failure;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => _load(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load(String term) async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final List<Worker> workers = await ref.read(workerSearchProvider)(term);
      if (!mounted) return;
      setState(() {
        _workers = workers;
        _loading = false;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _failure = failure;
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _failure = const UnknownFailure();
        _loading = false;
      });
    }
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _load(value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AppFailure? failure = _failure;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.sm),
                child: BkdTextField(
                  key: const Key('worker_picker_search'),
                  controller: _search,
                  label: l10n.adjustments_searchWorker,
                  prefixIcon: const Icon(Icons.search),
                  onChanged: _onSearch,
                ),
              ),
              Expanded(
                child: switch ((_loading, failure)) {
                  (true, _) => const BkdSkeletonList(itemCount: 5),
                  (false, final AppFailure failure) => Padding(
                    padding: const EdgeInsets.all(BkdSpacing.lg),
                    child: failure is NetworkFailure
                        ? BkdOfflineState(onRetry: () => _load(_search.text))
                        : BkdErrorState(
                            message: ErrorMessageResolver(l10n)
                                .forFailure(failure, includeSupportCode: false),
                            onRetry: () => _load(_search.text),
                          ),
                  ),
                  _ when _workers.isEmpty => Padding(
                    padding: const EdgeInsets.all(BkdSpacing.lg),
                    child: BkdEmptyState(
                      title: l10n.adjustments_noWorker,
                      icon: Icons.person_search_outlined,
                    ),
                  ),
                  _ => ListView(
                    padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.md),
                    children: <Widget>[
                      for (final worker in _workers)
                        BkdListTile(
                          key: Key('worker_pick_${worker.workerId}'),
                          title: worker.fullName,
                          subtitle: '${worker.code} · ${worker.payCurrency}',
                          trailing: widget.selectedId == worker.workerId
                              ? const Icon(Icons.check)
                              : null,
                          onTap: () => Navigator.of(context).pop(worker),
                        ),
                    ],
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
