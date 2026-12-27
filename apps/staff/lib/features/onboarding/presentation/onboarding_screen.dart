import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../preferences/application/preferences_controller.dart';

/// The first-run introduction of the staff app (C1.6 / S0.1).
///
/// Three pages explain the staff jobs — the dashboard, sales and inventory.
/// The device language is already applied by [preferencesProvider], so there
/// is no language question here; the user changes it later from Settings.
///
/// Skip and Get started both write the first-run flag. The router watches the
/// preferences provider, so the move to sign-in (or to the restored shell)
/// happens on its own.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();

  int _index = 0;
  bool _finishing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await ref.read(preferencesProvider.notifier).completeOnboarding();
  }

  void _next(int pageCount) {
    if (_index == pageCount - 1) {
      _finish();
      return;
    }
    if (BkdMotion.reduced(context)) {
      _controller.jumpToPage(_index + 1);
    } else {
      _controller.animateToPage(_index + 1, duration: BkdMotion.slow, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<_OnboardingPage> pages = <_OnboardingPage>[
      _OnboardingPage(
        illustration: BkdIllustration.staffDashboard,
        title: l10n.staff_onboarding_dashboard_title,
        body: l10n.staff_onboarding_dashboard_body,
      ),
      _OnboardingPage(
        illustration: BkdIllustration.staffSales,
        title: l10n.staff_onboarding_sales_title,
        body: l10n.staff_onboarding_sales_body,
      ),
      _OnboardingPage(
        illustration: BkdIllustration.staffInventory,
        title: l10n.staff_onboarding_inventory_title,
        body: l10n.staff_onboarding_inventory_body,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                BkdSpacing.lg,
                BkdSpacing.sm,
                BkdSpacing.sm,
                0,
              ),
              child: Row(
                children: <Widget>[
                  const BkdBrandMark(size: 32),
                  const Spacer(),
                  TextButton(
                    key: const Key('onboarding_skip'),
                    onPressed: _finishing ? null : _finish,
                    child: Text(l10n.onboarding_skip),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  return _OnboardingPageView(page: pages[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BkdSpacing.lg,
                BkdSpacing.sm,
                BkdSpacing.lg,
                BkdSpacing.lg,
              ),
              child: Column(
                children: <Widget>[
                  _PageDots(
                    count: pages.length,
                    index: _index,
                    semanticLabel: l10n.onboarding_page_of(_index + 1, pages.length),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdButton(
                    key: const Key('onboarding_next'),
                    label: _index == pages.length - 1
                        ? l10n.onboarding_start
                        : l10n.onboarding_next,
                    expand: true,
                    loading: _finishing,
                    onPressed: () => _next(pages.length),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page of copy, already localised.
final class _OnboardingPage {
  const _OnboardingPage({required this.illustration, required this.title, required this.body});

  final BkdIllustration illustration;
  final String title;
  final String body;
}

/// The illustration, title and explanation of one page.
///
/// The whole page scrolls: a short phone with a large text scale must still be
/// able to reach the explanation, and the button below the PageView stays put.
class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: BkdSpacing.lg, vertical: BkdSpacing.md),
      child: Column(
        children: <Widget>[
          BkdIllustrationView(illustration: page.illustration, height: 240),
          const SizedBox(height: BkdSpacing.xl),
          Text(page.title, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
          const SizedBox(height: BkdSpacing.sm),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// The position dots under the pages; decorative, so they carry one label.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index, required this.semanticLabel});

  final int count;
  final int index;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int dot = 0; dot < count; dot++) ...<Widget>[
              if (dot > 0) const SizedBox(width: BkdSpacing.xs),
              AnimatedContainer(
                duration: BkdMotion.reduced(context) ? Duration.zero : BkdMotion.normal,
                curve: Curves.easeOut,
                width: dot == index ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dot == index ? scheme.primary : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
