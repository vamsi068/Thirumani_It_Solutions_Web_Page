import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/tilt_card.dart';
import '../widgets/ui_components.dart';

class ServicesPage extends StatelessWidget {
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String? presetService) onOpenQuote;

  const ServicesPage({
    super.key,
    required this.bundle,
    required this.onCtaAction,
    required this.onOpenQuote,
  });

  @override
  Widget build(BuildContext context) {
    final page = bundle.page('services');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final catalogHeader = _map(extra['catalog_header']);
    final customCard = _map(extra['custom_cta_card']);
    final whyChoose = _map(extra['why_choose']);
    final topCard = _map(extra['hero_top_card']);
    final bottomCard = _map(extra['hero_bottom_card']);
    final processTitle = (extra['process_title'] ?? '').toString();
    final homeExtra = bundle.page('home')?.extraData ?? const {};
    final brandsLabel =
        (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS')
            .toString();

    final catalogServices =
        bundle.services.where((s) => s.showOnServices).toList();
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Hero with ambient 3D light orbs
        ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedBg(dark: false)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: isMobile ? 36 : 48),
                child: PageContainer(
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 11,
                              child: _heroCopy(page, isMobile)
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .slideY(begin: 0.14, end: 0),
                            ),
                            const SizedBox(width: 44),
                            Expanded(
                              flex: 9,
                              child: _heroVisual(
                                page,
                                topCard,
                                bottomCard,
                                isMobile,
                              ).animate(delay: 180.ms).fadeIn(duration: 650.ms),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heroCopy(page, isMobile),
                            const SizedBox(height: 36),
                            _heroVisual(page, topCard, bottomCard, isMobile),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        // 2. Trusted Brands
        TrustedBrandsStrip(
          brands: bundle.trustedBrands,
          label: brandsLabel,
        ),

        // 3. Services Catalog Grid + Why Choose + Process
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              children: [
                EyebrowLabel(
                  text: (catalogHeader['eyebrow'] ?? '').toString(),
                  centered: true,
                ),
                const SizedBox(height: 10),
                RichHeadline(
                  parts: _titleParts(catalogHeader['title_parts']),
                  fontSize: isMobile ? 30 : 40,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    (catalogHeader['subtitle'] ?? '').toString(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(size: 15),
                  ),
                ),
                const SizedBox(height: 36),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 980
                        ? 3
                        : (constraints.maxWidth >= 620 ? 2 : 1);
                    final cardW =
                        (constraints.maxWidth - (cols - 1) * 24) / cols;

                    return Wrap(
                      spacing: 24,
                      runSpacing: 24,
                      children: [
                        ...catalogServices.map(
                          (service) => SizedBox(
                            width: cardW,
                            child: _serviceDetailCard(service),
                          ),
                        ),
                        SizedBox(
                          width: cardW,
                          child: _customCtaCard(customCard),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Why Choose Thirumani + Our Process
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sideBySide = constraints.maxWidth >= 900;
                    final whyCard = _whyChooseCard(whyChoose);
                    final processCard = HoverCard(
                      backgroundColor: AppColors.ivoryWarm,
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            processTitle,
                            style: AppTypography.display(size: 24),
                          ),
                          const SizedBox(height: 24),
                          ProcessStrip(
                            steps: bundle.processSteps,
                            centeredStyle: true,
                          ),
                        ],
                      ),
                    );

                    if (sideBySide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: whyCard),
                          const SizedBox(width: 24),
                          Expanded(child: processCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        whyCard,
                        const SizedBox(height: 24),
                        processCard,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. CTA Banner
        CtaBannerSection(banner: page.ctaBanner, onAction: onCtaAction),
      ],
    );
  }

  Widget _heroCopy(PageContent page, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.heroEyebrow),
        const SizedBox(height: 14),
        RichHeadline(
          parts: page.heroTitleParts,
          fontSize: isMobile ? 34 : 48,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(page.heroLead, style: AppTypography.body(size: 16)),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            if (page.heroPrimaryCta != null)
              LuxuryButton(
                label: page.heroPrimaryCta!.label,
                onPressed: () => onCtaAction(page.heroPrimaryCta!),
              ),
            if (page.heroSecondaryCta != null)
              LuxuryButton(
                label: page.heroSecondaryCta!.label,
                variant: LuxuryButtonVariant.outline,
                leadingIcon: Icons.play_circle_outline_rounded,
                onPressed: () => onCtaAction(page.heroSecondaryCta!),
              ),
          ],
        ),
        const SizedBox(height: 26),
        StatsRow(stats: page.heroStats),
      ],
    );
  }

  Widget _heroVisual(
    PageContent page,
    Map<String, dynamic> topCard,
    Map<String, dynamic> bottomCard,
    bool isMobile,
  ) {
    return SizedBox(
      height: isMobile ? 300 : 370,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            width: isMobile ? 220 : 320,
            height: isMobile ? 190 : 260,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.gradNavy,
                borderRadius: BorderRadius.circular(140),
              ),
            ),
          ),
          Positioned(
            left: isMobile ? 0 : 12,
            right: isMobile ? 0 : 24,
            top: 22,
            bottom: 22,
            child: TiltCard(
              borderRadius: 20,
              maxTilt: 0.24,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.white, width: 4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AppNetworkImage(url: page.heroImageUrl),
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 0,
            child: _floatingCard(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(
                    icon: Icons.code_rounded,
                    navy: true,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (topCard['title'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        (topCard['sub'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 6,
            child: _floatingCard(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(
                    icon: Icons.verified_user_outlined,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (bottomCard['title'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        (bottomCard['sub'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text(
                        '★★★★★',
                        style: AppTypography.body(
                          size: 12,
                          color: AppColors.gold,
                          letterSpacing: 1.5,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceDetailCard(ServiceItem service) {
    return HoverCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: mapBackendIcon(service.iconKey), navy: true),
          const SizedBox(height: 18),
          Text(
            service.title,
            style: AppTypography.display(size: 22, weight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            service.fullDescription,
            style: AppTypography.body(size: 14),
          ),
          const SizedBox(height: 18),
          ...service.features.map(
            (feat) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CheckListItem(text: feat),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.ivoryBorder)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Starting From',
                      style: AppTypography.body(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: service.startingPrice,
                            style: AppTypography.display(
                              size: 23,
                              weight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: ' ${service.priceUnit}',
                            style: AppTypography.body(
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                GoldLinkButton(
                  label: 'Learn More →',
                  onTap: () => onOpenQuote(service.title),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _customCtaCard(Map<String, dynamic> card) {
    final settings = bundle.settings;
    return HoverCard(
      gradient: AppColors.gradNavy,
      borderColor: AppColors.gold.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EyebrowLabel(
                text: (card['eyebrow'] ?? '').toString(),
                onDark: true,
              ),
              const SizedBox(height: 12),
              RichHeadline(
                parts: _titleParts(card['title_parts']),
                fontSize: 26,
                onDark: true,
              ),
              const SizedBox(height: 12),
              Text(
                (card['description'] ?? '').toString(),
                style: AppTypography.body(
                  size: 14,
                  color: AppColors.textOnDarkMuted,
                ),
              ),
              const SizedBox(height: 22),
              LuxuryButton(
                label: (card['cta_label'] ?? '').toString(),
                variant: LuxuryButtonVariant.gold,
                onPressed: () => onOpenQuote('Custom Software'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.white.withValues(alpha: 0.14)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => launchExternalUri(settings.phoneHref),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 16,
                        color: AppColors.goldLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          settings.phoneDisplay,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 13.5,
                            color: AppColors.textOnDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => launchExternalUri(
                    'mailto:${card['email'] ?? settings.emailPrimary}',
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.mail_outline_rounded,
                        size: 16,
                        color: AppColors.goldLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          (card['email'] ?? settings.emailPrimary).toString(),
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 13.5,
                            color: AppColors.textOnDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _whyChooseCard(Map<String, dynamic> whyChoose) {
    final pillars = _listOfMaps(whyChoose['pillars']);

    return HoverCard(
      gradient: AppColors.gradNavy,
      borderColor: AppColors.gold.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichHeadline(
            parts: _titleParts(whyChoose['title_parts']),
            fontSize: 26,
            onDark: true,
          ),
          const SizedBox(height: 8),
          Text(
            (whyChoose['description'] ?? '').toString(),
            style: AppTypography.body(
              size: 14,
              color: AppColors.textOnDarkMuted,
            ),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 420 ? 2 : 1;
              final w = (constraints.maxWidth - (cols - 1) * 18) / cols;
              return Wrap(
                spacing: 18,
                runSpacing: 18,
                children: pillars.map((pillar) {
                  return SizedBox(
                    width: w,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          mapBackendIcon((pillar['icon'] ?? '').toString()),
                          size: 22,
                          color: AppColors.goldLight,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (pillar['title'] ?? '').toString(),
                                style: AppTypography.body(
                                  size: 14,
                                  weight: FontWeight.w700,
                                  color: AppColors.white,
                                  height: 1.25,
                                ),
                              ),
                              Text(
                                (pillar['sub'] ?? '').toString(),
                                style: AppTypography.body(
                                  size: 12.5,
                                  color: AppColors.textOnDarkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _floatingCard(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.ivoryBorder),
          boxShadow: AppColors.shadowMd,
        ),
        child: child,
      );
}

Map<String, dynamic> _map(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

List<TitlePart> _titleParts(dynamic raw) =>
    _listOfMaps(raw).map(TitlePart.fromJson).toList();
