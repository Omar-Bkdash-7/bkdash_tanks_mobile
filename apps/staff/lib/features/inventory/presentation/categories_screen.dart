import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/item_writes.dart';
import '../application/reference_controller.dart';
import '../domain/item_write.dart';

/// The category list of S4.4, and the one write the contract allows: a create.
///
/// The pinned contract has no edit or archive route for a category, so this
/// screen offers neither; it says so instead of showing a dead button.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<List<ItemCategory>> categories = ref.watch(itemCategoriesProvider);
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_categoriesTitle)),
      floatingActionButton: canAdjust
          ? FloatingActionButton.extended(
              key: const Key('inventory_category_new'),
              onPressed: () => showCategoryForm(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.inventory_categoryNew),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: categories.when(
              loading: () => const BkdSkeletonList(itemCount: 5),
              error: (error, _) => error is NetworkFailure
                  ? BkdOfflineState(onRetry: () => ref.invalidate(itemCategoriesProvider))
                  : BkdErrorState(
                      message: error is AppFailure ? error.message : null,
                      onRetry: () => ref.invalidate(itemCategoriesProvider),
                    ),
              data: (rows) => ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  Text(
                    l10n.inventory_categoriesNote,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  if (rows.isEmpty)
                    BkdEmptyState(
                      title: l10n.inventory_categoriesEmpty,
                      icon: Icons.category_outlined,
                    )
                  else
                    for (final category in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                        child: BkdCard(
                          padding: EdgeInsets.zero,
                          child: BkdListTile(
                            key: Key('category_${category.categoryId}'),
                            leading: const Icon(Icons.category_outlined),
                            title: category.name,
                            subtitle: category.nameEn == null
                                ? '${l10n.inventory_sortOrder}: ${category.sortOrder}'
                                : '${category.nameEn} · ${l10n.inventory_sortOrder}: ${category.sortOrder}',
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a name and a sort order, then creates the category once.
Future<void> showCategoryForm(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final String? name = await showBkdBottomSheet<String>(
    context: context,
    builder: (context) => const _CategoryFormSheet(),
  );
  if (name == null || !context.mounted) return;

  try {
    await ref
        .read(categoryWritesProvider)
        .create(CategoryWrite(name: name), idempotencyKey: BkdIdempotentIntent().key);
    if (!context.mounted) return;
    BkdSnackBars.success(context, l10n.inventory_categoryCreated);
  } on AppFailure catch (failure) {
    if (!context.mounted) return;
    BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
  }
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet();

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _nameEn = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _nameEn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.inventory_categoryNew, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_name'),
              controller: _name,
              label: l10n.inventory_categoryName,
              errorText: _error,
              autofocus: true,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_name_en'),
              controller: _nameEn,
              label: l10n.inventory_nameEn,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('category_save'),
              label: l10n.common_actionSave,
              expand: true,
              onPressed: () {
                final String name = _name.text.trim();
                if (name.isEmpty) {
                  setState(() => _error = l10n.inventory_nameRequired);
                  return;
                }
                Navigator.of(context).pop(name);
              },
            ),
          ],
        ),
      ),
    );
  }
}
