import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/item_image_picker.dart';
import '../application/item_writes.dart';
import '../application/reference_controller.dart';
import '../domain/item.dart';
import '../domain/item_image.dart';
import '../domain/item_write.dart';
import 'inventory_labels.dart';

/// The category list of S4.4: every active category with its sizes and picture.
///
/// A clerk with `inventory:adjust` adds, edits and deletes categories. Deleting
/// a category that items still reference is refused by the server with
/// `category_in_use`, and the refusal shows as a message instead of a crash.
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
                        child: _CategoryCard(
                          category: category,
                          canAdjust: canAdjust,
                          onEdit: () => showCategoryForm(context, ref, category: category),
                          onDelete: () => _deleteCategory(context, ref, category),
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.canAdjust,
    required this.onEdit,
    required this.onDelete,
  });

  final ItemCategory category;
  final bool canAdjust;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final TextStyle? detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return BkdCard(
      padding: EdgeInsets.zero,
      child: Padding(
        key: Key('category_${category.categoryId}'),
        padding: const EdgeInsets.all(BkdSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BkdItemImage(
              key: Key('category_image_${category.categoryId}'),
              url: category.imageUrl,
              size: 56,
              fallbackIcon: Icons.category_outlined,
              semanticLabel: category.name,
            ),
            const SizedBox(width: BkdSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(category.name, style: theme.textTheme.titleMedium),
                  if (category.nameEn != null &&
                      category.nameEn!.isNotEmpty &&
                      category.nameEn != category.name)
                    Text(category.nameEn!, style: detailStyle),
                  Text(
                    '${l10n.inventory_itemType}: '
                    '${category.itemType == null ? l10n.inventory_itemTypeAll : itemTypeLabel(l10n, category.itemType!)}',
                    key: Key('category_type_${category.categoryId}'),
                    style: detailStyle,
                  ),
                  Text('${l10n.inventory_sortOrder}: ${category.sortOrder}', style: detailStyle),
                  if (category.sizes.isNotEmpty)
                    Text(
                      categorySizesLabel(l10n, category.sizes),
                      key: Key('category_sizes_${category.categoryId}'),
                      style: detailStyle,
                    ),
                ],
              ),
            ),
            if (canAdjust)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    key: Key('category_edit_${category.categoryId}'),
                    tooltip: l10n.inventory_categoryEdit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    key: Key('category_delete_${category.categoryId}'),
                    tooltip: l10n.inventory_categoryDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _deleteCategory(BuildContext context, WidgetRef ref, ItemCategory category) async {
  final l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.inventory_categoryDelete),
      content: Text(l10n.inventory_categoryDeleteConfirm(category.name)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.common_actionCancel),
        ),
        FilledButton(
          key: const Key('category_delete_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.inventory_categoryDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await ref
        .read(categoryWritesProvider)
        .delete(category.categoryId, idempotencyKey: BkdIdempotentIntent().key);
    if (!context.mounted) return;
    BkdSnackBars.success(context, l10n.inventory_categoryDeleted);
  } on AppFailure catch (failure) {
    if (!context.mounted) return;
    BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
  }
}

/// Creates a category when [category] is null, otherwise edits it. The picked
/// picture uploads first and its key travels in the category write.
Future<void> showCategoryForm(BuildContext context, WidgetRef ref, {ItemCategory? category}) async {
  final l10n = AppLocalizations.of(context);
  final _CategoryDraft? draft = await showBkdBottomSheet<_CategoryDraft>(
    context: context,
    builder: (context) => _CategoryFormSheet(category: category),
  );
  if (draft == null || !context.mounted) return;

  final CategoryWrites writes = ref.read(categoryWritesProvider);
  try {
    String? imageKey = category == null ? null : (draft.imageRemoved ? null : category.imageKey);
    if (draft.pickedBytes != null) {
      final ItemImageUpload uploaded = await writes.uploadImage(
        draft.pickedBytes!,
        draft.pickedContentType!,
        idempotencyKey: BkdIdempotentIntent().key,
      );
      imageKey = uploaded.imageKey;
    }
    if (category == null) {
      await writes.create(
        CategoryWrite(
          name: draft.name,
          nameEn: draft.nameEn,
          itemType: draft.itemType,
          sortOrder: draft.sortOrder,
          sizes: draft.sizes,
          imageKey: imageKey,
        ),
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_categoryCreated);
    } else {
      await writes.update(
        category.categoryId,
        CategoryUpdate(
          name: draft.name,
          nameEn: draft.nameEn,
          itemType: draft.itemType,
          sortOrder: draft.sortOrder,
          sizes: draft.sizes,
          imageKey: imageKey,
        ),
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_categoryUpdated);
    }
  } on AppFailure catch (failure) {
    if (!context.mounted) return;
    BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
  }
}

class _CategoryDraft {
  const _CategoryDraft({
    required this.name,
    required this.nameEn,
    required this.itemType,
    required this.sortOrder,
    required this.sizes,
    required this.imageRemoved,
    this.pickedBytes,
    this.pickedContentType,
  });

  final String name;
  final String? nameEn;
  final ItemType? itemType;
  final int sortOrder;
  final List<int> sizes;
  final bool imageRemoved;
  final Uint8List? pickedBytes;
  final String? pickedContentType;
}

class _CategoryFormSheet extends ConsumerStatefulWidget {
  const _CategoryFormSheet({this.category});

  final ItemCategory? category;

  @override
  ConsumerState<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<_CategoryFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _nameEn;
  late final TextEditingController _sortOrder;
  late final TextEditingController _sizes;

  String? _nameError;
  String? _sortOrderError;
  String? _sizesError;
  String? _imageError;
  ItemType? _itemType;

  Uint8List? _pickedBytes;
  String? _pickedContentType;
  bool _imageRemoved = false;

  ItemCategory? get _category => widget.category;

  bool get _imagePresent =>
      _pickedBytes != null ||
      (!_imageRemoved && _category?.imageUrl != null && _category!.imageUrl!.isNotEmpty) ||
      (!_imageRemoved && _category?.imageKey != null);

  @override
  void initState() {
    super.initState();
    final ItemCategory? category = widget.category;
    _name = TextEditingController(text: category?.name ?? '');
    _nameEn = TextEditingController(text: category?.nameEn ?? '');
    _sortOrder = TextEditingController(text: '${category?.sortOrder ?? 0}');
    _sizes = TextEditingController(text: category?.sizes.join(', ') ?? '');
    _itemType = category?.itemType;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameEn.dispose();
    _sortOrder.dispose();
    _sizes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String? existingUrl = _pickedBytes == null && !_imageRemoved ? _category?.imageUrl : null;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _category == null ? l10n.inventory_categoryNew : l10n.inventory_categoryEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_name'),
              controller: _name,
              label: l10n.inventory_categoryName,
              errorText: _nameError,
              autofocus: _category == null,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_name_en'),
              controller: _nameEn,
              label: l10n.inventory_nameEn,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(80)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            Text(l10n.inventory_itemType, style: theme.textTheme.labelLarge),
            const SizedBox(height: BkdSpacing.xxs),
            Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xxs,
              children: <Widget>[
                ChoiceChip(
                  key: const Key('category_type_all'),
                  label: Text(l10n.inventory_itemTypeAll),
                  selected: _itemType == null,
                  onSelected: (_) => setState(() => _itemType = null),
                ),
                for (final type in ItemType.values)
                  ChoiceChip(
                    key: Key('category_type_${type.wireName}'),
                    label: Text(itemTypeLabel(l10n, type)),
                    selected: _itemType == type,
                    onSelected: (_) => setState(() => _itemType = type),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.inventory_categoryItemTypeHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_sort_order'),
              controller: _sortOrder,
              label: l10n.inventory_sortOrder,
              errorText: _sortOrderError,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
                LengthLimitingTextInputFormatter(5),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('category_sizes'),
              controller: _sizes,
              label: l10n.inventory_categorySizes,
              helperText: l10n.inventory_categorySizesHint,
              errorText: _sizesError,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(700)],
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdSectionHeader(title: l10n.inventory_image),
            BkdItemImage(
              key: const Key('category_image_preview'),
              bytes: _pickedBytes,
              url: existingUrl,
              width: double.infinity,
              height: 160,
              borderRadius: 16,
              fallbackIcon: Icons.category_outlined,
              semanticLabel: l10n.inventory_image,
            ),
            const SizedBox(height: BkdSpacing.xs),
            Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                BkdButton(
                  key: const Key('category_image_pick'),
                  label: _imagePresent ? l10n.inventory_imageChange : l10n.inventory_imageChoose,
                  icon: Icons.photo_library_outlined,
                  variant: BkdButtonVariant.secondary,
                  onPressed: _pickImage,
                ),
                if (_imagePresent)
                  TextButton(
                    key: const Key('category_image_remove'),
                    onPressed: _removeImage,
                    child: Text(l10n.inventory_imageRemove),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.inventory_imageHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (_imageError != null) ...<Widget>[
              const SizedBox(height: BkdSpacing.xxs),
              Text(_imageError!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('category_save'),
              label: l10n.common_actionSave,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final PickedItemImage? picked = await ref.read(itemImagePickerProvider)();
    if (!mounted || picked == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? contentType = picked.contentType;
    if (picked.bytes.isEmpty ||
        contentType == null ||
        !itemImageContentTypes.contains(contentType)) {
      setState(() => _imageError = l10n.inventory_imageInvalidType);
      return;
    }
    if (picked.bytes.length > itemImageMaxBytes) {
      setState(() => _imageError = l10n.inventory_imageTooLarge);
      return;
    }
    setState(() {
      _pickedBytes = picked.bytes;
      _pickedContentType = contentType;
      _imageRemoved = false;
      _imageError = null;
    });
  }

  void _removeImage() {
    setState(() {
      _pickedBytes = null;
      _pickedContentType = null;
      _imageRemoved = true;
      _imageError = null;
    });
  }

  void _save() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = _name.text.trim();
    final String? nameEn = _nameEn.text.trim().isEmpty ? null : _nameEn.text.trim();
    final int? sortOrder = int.tryParse(_sortOrder.text.trim());
    final List<int>? sizes = _parseSizes(_sizes.text);

    final String? nameError = name.isEmpty ? l10n.inventory_nameRequired : null;
    final String? sortOrderError = sortOrder == null || sortOrder < -1000 || sortOrder > 1000
        ? l10n.inventory_sortOrderInvalid
        : null;
    final String? sizesError = sizes == null ? l10n.inventory_categorySizesInvalid : null;

    setState(() {
      _nameError = nameError;
      _sortOrderError = sortOrderError;
      _sizesError = sizesError;
    });
    if (nameError != null || sortOrderError != null || sizesError != null) return;

    Navigator.of(context).pop(
      _CategoryDraft(
        name: name,
        nameEn: nameEn,
        itemType: _itemType,
        sortOrder: sortOrder!,
        sizes: sizes!,
        imageRemoved: _imageRemoved,
        pickedBytes: _pickedBytes,
        pickedContentType: _pickedContentType,
      ),
    );
  }

  /// Parses `500, 1000` into ascending unique liters; null when any token is
  /// not a positive whole number in range.
  static List<int>? _parseSizes(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) return const <int>[];
    final List<int> values = <int>[];
    for (final token in trimmed.split(RegExp(r'[,،\s]+'))) {
      if (token.isEmpty) continue;
      if (!RegExp(r'^\d+$').hasMatch(token)) return null;
      final int? value = int.tryParse(token);
      if (value == null || value < 1 || value > 1000000) return null;
      values.add(value);
    }
    return values.toSet().toList()..sort();
  }
}
