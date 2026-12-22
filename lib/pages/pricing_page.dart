import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/ui_components.dart';

class PricingPage extends StatefulWidget {
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String? presetService) onOpenQuote;

  const PricingPage({
    super.key,
    required this.bundle,
    required this.onCtaAction,
    required this.onOpenQuote,
  });

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  String _packageType = 'website';

  @override
  Widget build(BuildContext context) {
    final page = widget.bundle.page('pricing');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final promoText = (extra['promo_text'] ?? '').toString();
    final subNote = (extra['sub_note'] ?? '').toString();
    final trustStrip = _listOfMaps(extra['trust_strip']);
    final homeExtra = widget.bundle.page('home')?.extraData ?? const {};
    final brandsLabel =
        (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS')
            .toString();

    final plans = widget.bundle.pricingPlans
        .where((p) => p.packageType == _packageType)
        .toList();
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Pricing Hero with ambient 3D light orbs
        ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedBg(dark: false)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: isMobile ? 36 : 48),
                child: PageContainer(
                  child: Column(
                    children: [
                      EyebrowPill(text: page.heroEyebrow)
                          .animate()
                          .fadeIn(duration: 450.ms),
                      const SizedBox(height: 16),
                      RichHeadline(
                        parts: page.heroTitleParts,
                        fontSize: isMobile ? 34 : 48,
                        textAlign: TextAlign.center,
                      ).animate(delay: 120.ms).fadeIn(duration: 600.ms).slideY(begin: 0.16, end: 0),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Text(
                          page.heroLead,
                          textAlign: TextAlign.center,
                          style: AppTypography.body(size: 16),
                        ),
                      ).animate(delay: 240.ms).fadeIn(duration: 550.ms),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.ivoryBorder),
                              boxShadow: AppColors.shadowSm,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _segmentButton('Website', 'website'),
                                _segmentButton('Mobile App', 'app'),
                              ],
                            ),
                          ),
                          if (promoText.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.gradPromo,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.goldBorder),
                              ),
                              child: Text(
                                promoText,
                                style: AppTypography.body(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                        ],
                      ).animate(delay: 340.ms).fadeIn(duration: 500.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. Trusted Brands
        TrustedBrandsStrip(
          brands: widget.bundle.trustedBrands,
          label: brandsLabel,
        ),

        // 3. Pricing Cards & Trust Strip
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (subNote.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      subNote,
                      style: AppTypography.body(
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 960
                        ? 3
                        : (constraints.maxWidth >= 620 ? 2 : 1);
                    final cardW =
                        (constraints.maxWidth - (cols - 1) * 26) / cols;

                    return Wrap(
                      spacing: 26,
                      runSpacing: 28,
                      alignment: WrapAlignment.center,
                      children: plans.map((plan) {
                        return SizedBox(
                          width: cardW,
                          child: _pricingCard(plan),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 44),
                if (trustStrip.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.ivoryBorder),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 860
                            ? 4
                            : (constraints.maxWidth >= 500 ? 2 : 1);
                        final w = (constraints.maxWidth - (cols - 1) * 18) / cols;
                        return Wrap(
                          spacing: 18,
                          runSpacing: 16,
                          children: trustStrip.map((item) {
                            return SizedBox(
                              width: w,
                              child: Row(
                                children: [
                                  Icon(
                                    mapBackendIcon(
                                      (item['icon'] ?? '').toString(),
                                    ),
                                    size: 24,
                                    color: AppColors.goldDark,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      (item['label'] ?? '').toString(),
                                      style: AppTypography.body(
                                        size: 13.5,
                                        weight: FontWeight.w600,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // 4. CTA Banner
        CtaBannerSection(banner: page.ctaBanner, onAction: widget.onCtaAction),
      ],
    );
  }

  Widget _segmentButton(String label, String value) {
    final active = _packageType == value;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => setState(() => _packageType = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x380F1B3D),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTypography.body(
              size: 14,
              weight: FontWeight.w600,
              color: active ? AppColors.white : AppColors.textBody,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pricingCard(PricingPlan plan) {
    final featured = plan.isFeatured;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        HoverCard(
          backgroundColor: featured ? AppColors.navy : AppColors.white,
          gradient: featured ? AppColors.gradNavy : null,
          highlightBorder: featured,
          borderRadius: 20,
          shadows: featured ? AppColors.shadowLg : AppColors.shadowSm,
          padding: const EdgeInsets.fromLTRB(28, 38, 28, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: IconBadge(
                  icon: mapBackendIcon(plan.iconKey),
                  navy: featured,
                  size: 50,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                plan.tierName,
                textAlign: TextAlign.center,
                style: AppTypography.display(
                  size: 22,
                  weight: FontWeight.w600,
                  color: featured ? AppColors.white : AppColors.navy,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                plan.description,
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  size: 13.5,
                  color: featured
                      ? AppColors.textOnDarkMuted
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: featured
                          ? AppColors.gold.withValues(alpha: 0.28)
                          : AppColors.ivoryBorder,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: plan.price,
                            style: AppTypography.display(
                              size: 40,
                              weight: FontWeight.w700,
                              color:
                                  featured ? AppColors.white : AppColors.navy,
                            ),
                          ),
                          TextSpan(
                            text: ' ${plan.priceUnit}',
                            style: AppTypography.body(
                              size: 13.5,
                              weight: FontWeight.w500,
                              color: featured
                                  ? AppColors.goldLight
                                  : AppColors.goldDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plan.submeta,
                      style: AppTypography.body(
                        size: 12.5,
                        color: featured
                            ? AppColors.textOnDarkMuted
                            : AppColors.textMuted,
                      ),
                    ),
                    if (plan.valuePill.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          plan.valuePill,
                          style: AppTypography.body(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              ...plan.features.map(
                (feat) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CheckListItem(text: feat, onDark: featured),
                ),
              ),
              if (plan.bonusNote.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  plan.bonusNote,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 12.5,
                    color: AppColors.goldLight,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              LuxuryButton(
                label: plan.ctaLabel,
                fullWidth: true,
                variant: featured
                    ? LuxuryButtonVariant.gold
                    : LuxuryButtonVariant.outline,
                onPressed: () => widget.onOpenQuote(plan.quotePreset),
              ),
              if (plan.footerNote.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  plan.footerNote,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (plan.badgeText.isNotEmpty)
          Positioned(
            top: -15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.gradGold,
                borderRadius: BorderRadius.circular(999),
                boxShadow: AppColors.shadowGold,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 15,
                    color: AppColors.navyDeep,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    plan.badgeText,
                    style: AppTypography.body(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: AppColors.navyDeep,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}
