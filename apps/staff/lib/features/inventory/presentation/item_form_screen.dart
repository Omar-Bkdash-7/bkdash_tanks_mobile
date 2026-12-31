import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/item_image_picker.dart';
import '../application/item_writes.dart';
import '../application/reference_controller.dart';
import '../application/stock_controllers.dart';
import '../domain/item.dart';
import '../domain/item_image.dart';
import '../domain/item_write.dart';
import '../domain/stock.dart';
import 'inventory_labels.dart';

/// The create and edit form of S4.4.
///
/// A write needs `inventory:adjust`; without it the screen is the forbidden
/// state, and the server would refuse the call anyway. The contract has no
/// `GET /v1/items/:id`, so an edit pre-fills the fields the balance row carries
/// and leaves the rest empty: the `PATCH` omits an empty field, so an untouched
/// form never clears data the app could not read.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.itemId, this.initialRow});

  /// Null for a create.
  final String? itemId;

  /// The balance row the caller opened; it is the only snapshot of the item the
  /// contract can give, so an edit without it cannot start.
  final StockBalance? initialRow;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final TextEditingController _sku = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _nameEn = TextEditingController();
  final TextEditingController _barcode = TextEditingController();
  final TextEditingController _groupCode = TextEditingController();
  final TextEditingController _minStockLevel = TextEditingController();
  final TextEditingController _description = TextEditingController();

  ItemType _type = ItemType.finishedGood;
  String? _unitCode;
  String? _categoryId;
  TankShape _shape = TankShape.verticalCylinder;
  int? _capacityLiters;
  String? _tankColor;

  /// The identity the form opened with, so a `PATCH` sends only the changes.
  ItemIdentity? _baseline;
  StockBalance? _seed;
  bool _loading = true;

  /// Field path → the message under that field.
  final Map<String, String> _fieldErrors = <String, String>{};
  String? _formError;

  /// A newly picked picture, uploaded before the item write.
  Uint8List? _pickedImageBytes;
  String? _pickedImageType;
  String? _imageError;
  bool _imageRemoved = false;

  /// The stored key of the upload for [_pickedImageBytes], so a retry after a
  /// failed item write reuses the uploaded picture instead of uploading a
  /// second orphan copy. Cleared whenever the picked picture changes.
  String? _uploadedImageKey;
  BkdIdempotentIntent _imageIntent = BkdIdempotentIntent();

  /// True while upload and write are in flight; the picture controls are
  /// locked so the cached key always belongs to the bytes on screen.
  bool _saving = false;

  bool get _editing => widget.itemId != null;

  bool get _imagePresent =>
      _pickedImageBytes != null ||
      (!_imageRemoved && (_seed?.imageUrl != null || _baseline?.imageKey != null));

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  void dispose() {
    _sku.dispose();
    _name.dispose();
    _nameEn.dispose();
    _barcode.dispose();
    _groupCode.dispose();
    _minStockLevel.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final StockBalance? balance = widget.initialRow;
    if (widget.itemId == null) {
      setState(() => _loading = false);
      return;
    }
    if (balance == null) {
      // The contract cannot read one item by id, so an edit needs the row the
      // caller opened; a cold link has nothing to pre-fill.
      setState(() {
        _loading = false;
        _formError = AppLocalizations.of(context).inventory_itemOpenFromList;
      });
      return;
    }
    try {
      _seed = balance;
      _baseline = ItemIdentity.ofBalance(balance);
      _sku.text = balance.sku;
      _name.text = balance.name;
      _nameEn.text = balance.nameEn ?? '';
      _minStockLevel.text = balance.minStockLevel ?? '';
      _type = balance.type;
      _unitCode = balance.unitCode;
      setState(() => _loading = false);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _formError = error is AppFailure
            ? ErrorMessageResolver(AppLocalizations.of(context)).forFailure(error)
            : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l10n.inventory_itemEdit : l10n.inventory_itemNew)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: !canAdjust
                ? const BkdForbiddenState()
                : _loading
                ? const BkdSkeletonList(itemCount: 6)
                : _form(l10n),
          ),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final List<MeasurementUnit> allUnits =
        ref.watch(measurementUnitsProvider).asData?.value ?? const <MeasurementUnit>[];
    final List<ItemCategory> allCategories =
        ref.watch(itemCategoriesProvider).asData?.value ?? const <ItemCategory>[];
    final List<MeasurementUnit> units = <MeasurementUnit>[
      for (final unit in allUnits)
        if (unitAppliesToItemType(unit, _type)) unit,
    ];
    final List<ItemCategory> categories = <ItemCategory>[
      for (final category in allCategories)
        if (categoryAppliesToItemType(category, _type)) category,
    ];

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdTextField(
          key: const Key('inventory_sku'),
          controller: _sku,
          label: l10n.inventory_sku,
          helperText: l10n.inventory_skuHint,
          errorText: _fieldErrors['sku'],
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(40)],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('inventory_name'),
          controller: _name,
          label: l10n.inventory_name,
          errorText: _fieldErrors['name'],
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(160)],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('inventory_name_en'),
          controller: _nameEn,
          label: l10n.inventory_nameEn,
          errorText: _fieldErrors['nameEn'],
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(160)],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdSectionHeader(title: l10n.inventory_image),
        BkdItemImage(
          key: const Key('inventory_image'),
          bytes: _pickedImageBytes,
          url: _pickedImageBytes == null && !_imageRemoved && _imagePresent
              ? _seed?.imageUrl
              : null,
          width: double.infinity,
          height: 180,
          borderRadius: 16,
          fallbackIcon: Icons.add_photo_alternate_outlined,
          semanticLabel: l10n.inventory_image,
        ),
        const SizedBox(height: BkdSpacing.xs),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            BkdButton(
              key: const Key('inventory_image_pick'),
              label: _imagePresent ? l10n.inventory_imageChange : l10n.inventory_imageChoose,
              icon: Icons.photo_library_outlined,
              variant: BkdButtonVariant.secondary,
              onPressed: _saving ? null : _pickImage,
            ),
            if (_imagePresent)
              TextButton(
                key: const Key('inventory_image_remove'),
                onPressed: _saving ? null : _removeImage,
                child: Text(l10n.inventory_imageRemove),
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          l10n.inventory_imageHint,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (_imageError != null || _fieldErrors['image'] != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.xxs),
          Text(
            _imageError ?? _fieldErrors['image']!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('inventory_barcode'),
          controller: _barcode,
          label: l10n.inventory_barcode,
          helperText: _editing ? l10n.inventory_barcodeEditHint : l10n.inventory_barcodeHint,
          errorText: _fieldErrors['barcode'],
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(64)],
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.inventory_itemType),
        Wrap(
          spacing: BkdSpacing.xs,
          runSpacing: BkdSpacing.xxs,
          children: <Widget>[
            for (final type in ItemType.values)
              ChoiceChip(
                key: Key('inventory_type_${type.wireName}'),
                label: Text(itemTypeLabel(l10n, type)),
                selected: _type == type,
                // The item type is immutable after creation: the update
                // contract carries no type, so the chips stay read-only here.
                onSelected: _editing ? null : (_) => _onTypeChanged(type, allUnits, allCategories),
              ),
          ],
        ),
        const SizedBox(height: BkdSpacing.md),
        _UnitField(
          units: units,
          allUnits: allUnits,
          unitCode: _unitCode,
          errorText: _fieldErrors['unitCode'],
          onChanged: (code) => setState(() => _unitCode = code),
        ),
        const SizedBox(height: BkdSpacing.sm),
        _CategoryField(
          categories: categories,
          allCategories: allCategories,
          categoryId: _categoryId,
          onChanged: (id) => _onCategoryChanged(id, allCategories),
        ),
        BkdAnimatedReveal(
          visible: _type == ItemType.finishedGood,
          child: Padding(
            padding: const EdgeInsets.only(top: BkdSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _tankSpecFields(l10n, allCategories, theme),
            ),
          ),
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('inventory_group'),
          controller: _groupCode,
          label: l10n.inventory_groupCode,
          errorText: _fieldErrors['groupCode'],
          textInputAction: TextInputAction.next,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(40)],
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdNumericField(
          key: const Key('inventory_min_stock'),
          controller: _minStockLevel,
          label: l10n.inventory_minStockLevel,
          errorText: _fieldErrors['minStockLevel'],
          kind: BkdNumericKind.quantity,
          suffixText: _unitCode,
        ),
        const SizedBox(height: BkdSpacing.sm),
        BkdTextField(
          key: const Key('inventory_description'),
          controller: _description,
          label: l10n.inventory_description,
          maxLines: 3,
          minLines: 2,
          inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(4000)],
        ),
        if (_formError != null) ...<Widget>[
          const SizedBox(height: BkdSpacing.sm),
          Text(_formError!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: BkdSpacing.lg),
        BkdIdempotentButton(
          key: const Key('inventory_save'),
          label: _editing ? l10n.common_actionSave : l10n.inventory_itemCreate,
          icon: Icons.save_outlined,
          expand: true,
          onSubmit: _save,
        ),
        const SizedBox(height: BkdSpacing.md),
      ],
    );
  }

  /// Switching the item type clears a unit or category that the new type does
  /// not offer, so the form never keeps a hidden invalid choice.
  void _onTypeChanged(
    ItemType type,
    List<MeasurementUnit> allUnits,
    List<ItemCategory> allCategories,
  ) {
    if (_type == type) return;
    setState(() {
      _type = type;
      final MeasurementUnit? unit = _find(allUnits, _unitCode);
      if (unit != null && !unitAppliesToItemType(unit, type)) {
        _unitCode = null;
      }
      final ItemCategory? category = _categoryId == null
          ? null
          : categoryById(allCategories, _categoryId!);
      if (category != null && !categoryAppliesToItemType(category, type)) {
        _categoryId = null;
        _capacityLiters = null;
      }
    });
  }

  void _onCategoryChanged(String? id, List<ItemCategory> categories) {
    setState(() {
      _categoryId = id;
      final ItemCategory? category = id == null ? null : categoryById(categories, id);
      if (category != null) {
        final TankShape? shape = tankShapeForCategory(category);
        if (shape != null) _shape = shape;
      }
      final List<int> sizes = category?.sizes ?? const <int>[];
      if (_capacityLiters != null && !sizes.contains(_capacityLiters)) {
        _capacityLiters = null;
      }
    });
  }

  /// The fields a finished-good create requires: capacity (from the category's
  /// sizes when it has them), shape and color.
  List<Widget> _tankSpecFields(
    AppLocalizations l10n,
    List<ItemCategory> categories,
    ThemeData theme,
  ) {
    final ItemCategory? category = _categoryId == null
        ? null
        : categoryById(categories, _categoryId!);
    final List<int> sizes = category?.sizes ?? const <int>[];
    return <Widget>[
      BkdSectionHeader(title: l10n.inventory_tankSpec),
      _CapacityField(
        sizes: sizes,
        capacityLiters: _capacityLiters,
        errorText: _fieldErrors['capacityLiters'],
        onChanged: (size) => setState(() => _capacityLiters = size),
      ),
      const SizedBox(height: BkdSpacing.sm),
      Text(l10n.inventory_tankShape, style: theme.textTheme.labelLarge),
      const SizedBox(height: BkdSpacing.xxs),
      Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xxs,
        children: <Widget>[
          for (final shape in TankShape.values)
            ChoiceChip(
              key: Key('inventory_shape_${shape.wireName}'),
              label: Text(tankShapeLabel(l10n, shape)),
              selected: _shape == shape,
              onSelected: (_) => setState(() => _shape = shape),
            ),
        ],
      ),
      const SizedBox(height: BkdSpacing.sm),
      Text(l10n.inventory_tankColor, style: theme.textTheme.labelLarge),
      const SizedBox(height: BkdSpacing.xxs),
      Wrap(
        spacing: BkdSpacing.xs,
        runSpacing: BkdSpacing.xxs,
        children: <Widget>[
          for (final color in tankColors)
            ChoiceChip(
              key: Key('inventory_color_$color'),
              label: Text(tankColorLabel(l10n, color)),
              selected: _tankColor == color,
              onSelected: (_) => setState(() => _tankColor = color),
            ),
        ],
      ),
      if (_fieldErrors['color'] != null) ...<Widget>[
        const SizedBox(height: BkdSpacing.xxs),
        Text(_fieldErrors['color']!, style: TextStyle(color: theme.colorScheme.error)),
      ],
    ];
  }

  Future<void> _pickImage() async {
    if (_saving) return;
    final PickedItemImage? picked = await ref.read(itemImagePickerProvider)();
    if (!mounted || picked == null || _saving) return;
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
      _pickedImageBytes = picked.bytes;
      _pickedImageType = contentType;
      _imageRemoved = false;
      _imageError = null;
      _fieldErrors.remove('image');
      _uploadedImageKey = null;
      _imageIntent = BkdIdempotentIntent();
    });
  }

  void _removeImage() {
    if (_saving) return;
    setState(() {
      _pickedImageBytes = null;
      _pickedImageType = null;
      _imageRemoved = true;
      _imageError = null;
      _uploadedImageKey = null;
      _imageIntent = BkdIdempotentIntent();
    });
  }

  Future<void> _save(String writeKey) async {
    final l10n = AppLocalizations.of(context);
    final String sku = _sku.text.trim();
    final String name = _name.text.trim();
    final String unitCode = _unitCode ?? '';
    final String minStockLevel = _minStockLevel.text.trim();
    final bool isTank = _type == ItemType.finishedGood;
    // A create needs the whole tank spec of a finished good; an edit only
    // touches it once the clerk fills the capacity or color. The item type is
    // fixed on edit, so the create and edit cases cannot mix.
    final bool tankRequired =
        isTank && (!_editing || _capacityLiters != null || _tankColor != null);

    final Map<String, String> errors = <String, String>{
      if (!RegExp(r'^[A-Za-z0-9._-]{1,40}$').hasMatch(sku)) 'sku': l10n.inventory_skuInvalid,
      if (name.isEmpty) 'name': l10n.inventory_nameRequired,
      if (!_imagePresent) 'image': l10n.inventory_imageRequired,
      if (unitCode.isEmpty) 'unitCode': l10n.inventory_unitRequired,
      if (minStockLevel.isNotEmpty && !RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(minStockLevel))
        'minStockLevel': l10n.inventory_quantityInvalid,
      if (tankRequired &&
          (_capacityLiters == null || _capacityLiters! < 1 || _capacityLiters! > 1000000))
        'capacityLiters': l10n.inventory_tankCapacityRequired,
      if (tankRequired && _tankColor == null) 'color': l10n.inventory_tankColorRequired,
    };
    setState(() {
      _fieldErrors
        ..clear()
        ..addAll(errors);
      _formError = null;
    });
    if (errors.isNotEmpty) {
      // A local refusal must not look like a completed save.
      throw StateError('the form is not valid');
    }

    setState(() => _saving = true);
    try {
      String? imageKey = _imageRemoved ? null : _baseline?.imageKey;
      if (_pickedImageBytes != null) {
        if (_uploadedImageKey == null) {
          try {
            final ItemImageUpload uploaded = await ref
                .read(itemWritesProvider)
                .uploadImage(
                  _pickedImageBytes!,
                  _pickedImageType!,
                  idempotencyKey: _imageIntent.key,
                );
            _uploadedImageKey = uploaded.imageKey;
          } on AppFailure catch (failure) {
            if (!mounted) return;
            setState(() => _formError = ErrorMessageResolver(l10n).forFailure(failure));
            rethrow;
          }
        }
        imageKey = _uploadedImageKey;
      }

      final ItemWrite write = ItemWrite(
        sku: sku,
        type: _type,
        name: name,
        unitCode: unitCode,
        barcode: _barcode.text,
        nameEn: _nameEn.text,
        description: _description.text,
        categoryId: _categoryId,
        groupCode: _groupCode.text,
        minStockLevel: minStockLevel,
        tankSpec: tankRequired && _capacityLiters != null && _tankColor != null
            ? TankSpecWrite(capacityLiters: _capacityLiters!, shape: _shape, color: _tankColor!)
            : null,
        imageKey: imageKey,
      );

      try {
        if (_editing) {
          await ref
              .read(itemWritesProvider)
              .update(
                widget.itemId!,
                write,
                baseline: _baseline ?? ItemIdentity.ofBalance(_seed!),
                idempotencyKey: writeKey,
              );
        } else {
          await ref.read(itemWritesProvider).create(write, idempotencyKey: writeKey);
        }
        if (!mounted) return;
        BkdSnackBars.success(
          context,
          _editing ? l10n.inventory_itemSaved : l10n.inventory_itemCreated,
        );
        context.go(AppRoutes.inventory);
      } on ValidationFailure catch (failure) {
        if (!mounted) return;
        setState(() {
          _fieldErrors
            ..clear()
            ..addAll(<String, String>{
              for (final path in failure.fieldErrors.keys)
                path == 'imageKey' ? 'image' : path: failure.fieldErrors[path]!.join('\n'),
            });
        });
        rethrow;
      } on BusinessFailure catch (failure) {
        if (!mounted) return;
        setState(() {
          if (failure.businessCode == 'duplicate_barcode') {
            _fieldErrors['barcode'] = l10n.inventory_barcodeDuplicate;
          } else {
            _formError = ErrorMessageResolver(l10n).forFailure(failure);
          }
        });
        rethrow;
      } on ConflictFailure catch (failure) {
        if (!mounted) return;
        await _handleConflict(failure, l10n);
        rethrow;
      } on AppFailure catch (failure) {
        if (!mounted) return;
        setState(() => _formError = ErrorMessageResolver(l10n).forFailure(failure));
        rethrow;
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// A lost race: show what the server holds and let the clerk reload it.
  Future<void> _handleConflict(ConflictFailure failure, AppLocalizations l10n) async {
    if (failure.reason != ConflictReason.versionConflict) return;
    final BkdConflictChoice? choice = await showBkdVersionConflictSheet(
      context: context,
      conflict: BkdVersionConflict(message: l10n.inventory_itemConflict),
    );
    if (choice == null || !mounted) return;
    ref.invalidate(itemAvailabilityProvider(widget.itemId!));
    context.go(AppRoutes.inventory);
  }
}

/// The unit picker: units are read-only, so this is a sheet, not a form field.
class _UnitField extends StatelessWidget {
  const _UnitField({
    required this.units,
    this.allUnits,
    required this.unitCode,
    required this.onChanged,
    this.errorText,
  });

  /// The units offered for the selected item type.
  final List<MeasurementUnit> units;

  /// Every unit, so an existing item keeps showing a unit that an admin has
  /// since removed from its type.
  final List<MeasurementUnit>? allUnits;
  final String? unitCode;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final MeasurementUnit? selected = _find(allUnits ?? units, unitCode);
    final bool hasAnyUnit = (allUnits ?? units).isNotEmpty;

    return InkWell(
      key: const Key('inventory_unit'),
      onTap: units.isEmpty
          ? null
          : () async {
              final MeasurementUnit? picked = await showModalBottomSheet<MeasurementUnit>(
                context: context,
                showDragHandle: true,
                builder: (context) => ListView(
                  children: <Widget>[
                    for (final unit in units)
                      ListTile(
                        key: Key('inventory_unit_${unit.code}'),
                        title: Text(unit.label),
                        selected: unit.code == unitCode,
                        onTap: () => Navigator.of(context).pop(unit),
                      ),
                  ],
                ),
              );
              if (picked != null) onChanged(picked.code);
            },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.inventory_unit,
          errorText: errorText,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          selected?.label ??
              (units.isEmpty
                  ? (hasAnyUnit
                        ? l10n.inventory_unitsForTypeEmpty
                        : l10n.inventory_unitsUnavailable)
                  : ''),
        ),
      ),
    );
  }
}

/// The category picker: only active categories, so an archived one is never
/// attached to a new item (S4.4).
class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.categories,
    this.allCategories,
    required this.categoryId,
    required this.onChanged,
  });

  /// The active categories offered for the selected item type.
  final List<ItemCategory> categories;

  /// Every active category, so the selected label still resolves when needed.
  final List<ItemCategory>? allCategories;
  final String? categoryId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ItemCategory? selected = categoryId == null
        ? null
        : categoryById(allCategories ?? categories, categoryId!);

    return InkWell(
      key: const Key('inventory_category'),
      onTap: () async {
        final ItemCategory? picked = await showModalBottomSheet<ItemCategory>(
          context: context,
          showDragHandle: true,
          builder: (context) => categories.isEmpty
              ? ListView(
                  children: <Widget>[
                    ListTile(
                      key: const Key('inventory_categories_empty'),
                      title: Text(l10n.inventory_categoriesForTypeEmpty),
                    ),
                  ],
                )
              : ListView(
                  children: <Widget>[
                    for (final category in categories)
                      ListTile(
                        key: Key('inventory_category_${category.categoryId}'),
                        title: Text(category.label),
                        selected: category.categoryId == categoryId,
                        onTap: () => Navigator.of(context).pop(category),
                      ),
                  ],
                ),
        );
        if (picked != null) onChanged(picked.categoryId);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.inventory_category,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(selected?.label ?? l10n.inventory_categoryNone),
      ),
    );
  }
}

/// The capacity picker: the sizes come from the selected category, so it is a
/// sheet like the unit and category fields.
class _CapacityField extends StatelessWidget {
  const _CapacityField({
    required this.sizes,
    required this.capacityLiters,
    required this.onChanged,
    this.errorText,
  });

  final List<int> sizes;
  final int? capacityLiters;
  final ValueChanged<int> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool hasSizes = sizes.isNotEmpty;
    final int? selected = capacityLiters != null && sizes.contains(capacityLiters)
        ? capacityLiters
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          key: const Key('inventory_capacity'),
          onTap: hasSizes
              ? () async {
                  final int? picked = await showModalBottomSheet<int>(
                    context: context,
                    showDragHandle: true,
                    builder: (context) => ListView(
                      children: <Widget>[
                        for (final size in sizes)
                          ListTile(
                            key: Key('inventory_capacity_$size'),
                            title: Text(tankSizeLabel(l10n, size)),
                            selected: size == selected,
                            onTap: () => Navigator.of(context).pop(size),
                          ),
                      ],
                    ),
                  );
                  if (picked != null) onChanged(picked);
                }
              : null,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.inventory_tankCapacity,
              errorText: errorText,
              enabled: hasSizes,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              selected != null
                  ? tankSizeLabel(l10n, selected)
                  : hasSizes
                  ? l10n.inventory_tankCapacitySelect
                  : l10n.inventory_tankCapacityNeedCategory,
            ),
          ),
        ),
        const SizedBox(height: BkdSpacing.xxs),
        Text(
          l10n.inventory_tankCapacityHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

MeasurementUnit? _find(List<MeasurementUnit> units, String? code) {
  if (code == null) return null;
  for (final unit in units) {
    if (unit.code == code) return unit;
  }
  return null;
}
