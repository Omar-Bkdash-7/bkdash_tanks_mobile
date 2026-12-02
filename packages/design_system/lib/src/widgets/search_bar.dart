import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// A search field that reports after the user stops typing.
///
/// The debounce belongs to the widget so every screen cannot choose a different
/// delay; [onSubmitted] still fires immediately when the keyboard action is
/// used.
class BkdSearchBar extends StatefulWidget {
  const BkdSearchBar({
    super.key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.debounce = const Duration(milliseconds: 300),
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Duration debounce;
  final bool autofocus;

  @override
  State<BkdSearchBar> createState() => _BkdSearchBarState();
}

class _BkdSearchBarState extends State<BkdSearchBar> {
  late TextEditingController _controller;
  late bool _ownsController;
  late Debouncer _debouncer;

  @override
  void initState() {
    super.initState();
    _attach(widget.controller);
    _debouncer = Debouncer(delay: widget.debounce);
  }

  void _attach(TextEditingController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  void _detach() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) _controller.dispose();
  }

  @override
  void didUpdateWidget(BkdSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detach();
      _attach(widget.controller);
    }
    if (oldWidget.debounce != widget.debounce) {
      _debouncer.dispose();
      _debouncer = Debouncer(delay: widget.debounce);
    }
  }

  void _onTextChanged() {
    setState(() {});
    _debouncer.run(() => widget.onChanged?.call(_controller.text));
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    widget.onChanged?.call('');
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) {
        _debouncer.cancel();
        widget.onSubmitted?.call(value);
      },
      decoration: InputDecoration(
        hintText: widget.hintText ?? l10n.common_searchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.common_actionClear,
                onPressed: _clear,
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}
