import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';

/// A bottom sheet that follows the theme and stays above the keyboard.
Future<T?> showBkdBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: builder(context),
    ),
  );
}

/// Confirms that the user wants to close the app on a system back press.
///
/// Returns true only when the user chooses to exit; cancel and dismissal keep
/// the app open.
Future<bool> showBkdExitDialog(BuildContext context) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        key: const Key('exit_confirm_dialog'),
        title: Text(l10n.common_exitTitle),
        content: Text(l10n.common_exitBody),
        actions: <Widget>[
          TextButton(
            key: const Key('exit_confirm_cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          FilledButton(
            key: const Key('exit_confirm_exit'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.common_exitConfirm),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Asks for a typed reason before a destructive action (cancel, void, reject).
///
/// Returns the trimmed reason, or `null` when the user backs out. The caller
/// owns the action's wording through [confirmLabel]; the safe choice is always
/// the localised cancel.
Future<String?> showBkdReasonDialog({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  String? message,
  String? hintText,
  int minLength = 3,
  bool destructive = true,
}) {
  assert(minLength > 0, 'a reason must have a positive minimum length');
  return showDialog<String>(
    context: context,
    builder: (context) => _ReasonDialog(
      title: title,
      confirmLabel: confirmLabel,
      message: message,
      hintText: hintText,
      minLength: minLength,
      destructive: destructive,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.confirmLabel,
    required this.message,
    required this.hintText,
    required this.minLength,
    required this.destructive,
  });

  final String title;
  final String confirmLabel;
  final String? message;
  final String? hintText;
  final int minLength;
  final bool destructive;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.length < widget.minLength) {
      setState(() {
        _error = AppLocalizations.of(context).common_reasonRequired(widget.minLength);
      });
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!),
            const SizedBox(height: BkdSpacing.md),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: widget.hintText ?? l10n.common_reasonHint,
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.common_actionCancel),
        ),
        FilledButton(
          onPressed: _submit,
          style: widget.destructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
