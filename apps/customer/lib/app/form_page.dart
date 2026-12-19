import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';

/// A scrollable, width-limited page for the account and auth forms.
///
/// Keeps the title in the app bar and centres the content on wide screens so
/// every form shares the same width and padding.
class FormPage extends StatelessWidget {
  const FormPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                BkdSpacing.md,
                BkdSpacing.md,
                BkdSpacing.md,
                BkdSpacing.xl,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
