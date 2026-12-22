import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/tilt_card.dart';
import '../widgets/ui_components.dart';

class AboutPage extends StatelessWidget {
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String route) onNavigate;

  const AboutPage({
    super.key,
    required this.bundle,
    required this.onCtaAction,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final page = bundle.page('about');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final story = _map(extra['story']);
    final valuesHeader = _map(extra['values_header']);
    final journeyHeader = _map(extra['journey_header']);
    final teamHeader = _map(extra['team_header']);
    final homeExtra = bundle.page('home')?.extraData ?? const {};
    final brandsLabel = (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS').toString();

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. About Hero with ambient 3D orbs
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
                              child: _heroArchVisual(page, extra)
                                  .animate(delay: 180.ms)
                                  .fadeIn(duration: 650.ms),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heroCopy(page, isMobile),
                            const SizedBox(height: 36),
                            _heroArchVisual(page, extra),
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

        // 3. Our Story
        Container(
          color: AppColors.ivoryWarm,
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: _storyVisual(story)),
                      const SizedBox(width: 54),
                      Expanded(child: _storyCopy(story, isMobile)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _storyVisual(story),
                      const SizedBox(height: 36),
                      _storyCopy(story, isMobile),
                    ],
                  ),
          ),
        ),

        // 4. Mission, Vision, Promise with 3D Animated Orbs & TiltCards
        ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedBg(dark: true)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: PageContainer(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 820 ? 3 : 1;
                      final w = (constraints.maxWidth - (cols - 1) * 24) / cols;
                      return Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: bundle.aboutMissions.map((item) {
                          return SizedBox(
                            width: w,
                            child: TiltCard(
                              borderRadius: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 26,
                                  vertical: 34,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color:
                                        AppColors.gold.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      mapBackendIcon(item.iconKey),
                                      size: 34,
                                      color: AppColors.goldLight,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      item.title,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.display(
                                        size: 22,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item.description,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(
                                        size: 14,
                                        color: AppColors.textOnDarkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        // 5. Core Values
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              children: [
                EyebrowLabel(
                  text: (valuesHeader['eyebrow'] ?? '').toString(),
                  centered: true,
                ),
                const SizedBox(height: 10),
                Text(
                  (valuesHeader['title'] ?? '').toString(),
                  textAlign: TextAlign.center,
                  style: AppTypography.display(size: isMobile ? 30 : 40),
                ),
                const SizedBox(height: 36),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 980
                        ? 5
                        : (constraints.maxWidth >= 600 ? 3 : 1);
                    final w = (constraints.maxWidth - (cols - 1) * 20) / cols;
                    return Wrap(
                      spacing: 20,
                      runSpacing: 24,
                      alignment: WrapAlignment.center,
                      children: bundle.coreValues.map((val) {
                        return SizedBox(
                          width: w,
                          child: Column(
                            children: [
                              IconBadge(
                                icon: mapBackendIcon(val.iconKey),
                                circular: true,
                                size: 60,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                val.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.display(
                                  size: 18,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                val.description,
                                textAlign: TextAlign.center,
                                style: AppTypography.body(
                                  size: 13,
                                  color: AppColors.textMuted,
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
          ),
        ),

        // 6. Journey / Milestones
        Container(
          color: AppColors.ivoryWarm,
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              children: [
                EyebrowLabel(
                  text: (journeyHeader['eyebrow'] ?? '').toString(),
                  centered: true,
                ),
                const SizedBox(height: 10),
                Text(
                  (journeyHeader['title'] ?? '').toString(),
                  textAlign: TextAlign.center,
                  style: AppTypography.display(size: isMobile ? 30 : 40),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    (journeyHeader['subtitle'] ?? '').toString(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(size: 15),
                  ),
                ),
                const SizedBox(height: 36),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 1020
                        ? 6
                        : (constraints.maxWidth >= 600 ? 3 : 2);
                    final w = (constraints.maxWidth - (cols - 1) * 16) / cols;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 28,
                      children: bundle.milestones.map((m) {
                        return SizedBox(
                          width: w,
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: m.isHighlight ? null : AppColors.white,
                                  gradient:
                                      m.isHighlight ? AppColors.gradGold : null,
                                  border: Border.all(
                                    color: m.isHighlight
                                        ? AppColors.goldDark
                                        : AppColors.navy,
                                    width: 2,
                                  ),
                                  boxShadow: m.isHighlight
                                      ? AppColors.shadowGold
                                      : AppColors.shadowSm,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  m.year,
                                  style: AppTypography.display(
                                    size: 16,
                                    weight: FontWeight.w700,
                                    color: m.isHighlight
                                        ? AppColors.white
                                        : AppColors.navy,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                m.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.body(
                                  size: 14,
                                  weight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                m.description,
                                textAlign: TextAlign.center,
                                style: AppTypography.body(
                                  size: 12.5,
                                  color: AppColors.textMuted,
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
          ),
        ),

        // 7. Leadership Team
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EyebrowLabel(
                          text: (teamHeader['eyebrow'] ?? '').toString(),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          (teamHeader['title'] ?? '').toString(),
                          style: AppTypography.display(
                            size: isMobile ? 30 : 40,
                          ),
                        ),
                      ],
                    ),
                    GoldLinkButton(
                      label: (teamHeader['cta_label'] ?? '').toString(),
                      onTap: () => onNavigate('/contact'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 960
                        ? 4
                        : (constraints.maxWidth >= 560 ? 2 : 1);
                    final w = (constraints.maxWidth - (cols - 1) * 22) / cols;
                    return Wrap(
                      spacing: 22,
                      runSpacing: 22,
                      children: bundle.teamMembers.map((member) {
                        return SizedBox(
                          width: w,
                          child: HoverCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 230,
                                  width: double.infinity,
                                  child: AppNetworkImage(
                                    url: member.photoUrl,
                                    alignment: Alignment.topCenter,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              member.name,
                                              style: AppTypography.display(
                                                size: 17,
                                                weight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              member.role,
                                              style: AppTypography.body(
                                                size: 12.5,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: GestureDetector(
                                          onTap: () => launchExternalUri(
                                            member.linkedinUrl,
                                          ),
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: AppColors.goldSoft,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              'in',
                                              style: AppTypography.body(
                                                size: 12,
                                                weight: FontWeight.w800,
                                                color: AppColors.goldDark,
                                                height: 1.0,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 8. CTA Banner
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
        const SizedBox(height: 28),
        StatsRow(stats: page.heroStats),
      ],
    );
  }

  Widget _heroArchVisual(PageContent page, Map<String, dynamic> extra) {
    return SizedBox(
      height: 370,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: TiltCard(
              borderRadius: 20,
              maxTilt: 0.22,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(190),
                    topRight: Radius.circular(190),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  border: Border.all(color: AppColors.white, width: 5),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(185),
                    topRight: Radius.circular(185),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  child: AppNetworkImage(url: page.heroImageUrl),
                ),
              ),
            ),
          ),
          Positioned(
            left: -8,
            bottom: 18,
            child: Container(
              width: 215,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ivoryBorder),
                boxShadow: AppColors.shadowMd,
              ),
              child: Column(
                children: [
                  const IconBadge(icon: Icons.apartment_rounded, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    (extra['hero_badge_title'] ?? '').toString(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    (extra['hero_badge_sub'] ?? '').toString(),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _storyVisual(Map<String, dynamic> story) {
    return SizedBox(
      height: 320,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AppNetworkImage(
                url: (story['image_url'] ?? '').toString(),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: -14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                gradient: AppColors.gradNavy,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder),
                boxShadow: AppColors.shadowLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (story['badge_title'] ?? '').toString(),
                    style: AppTypography.display(
                      size: 20,
                      weight: FontWeight.w700,
                      color: AppColors.goldLight,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    (story['badge_sub'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.textOnDarkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _storyCopy(Map<String, dynamic> story, bool isMobile) {
    final checks = (story['checks'] is List)
        ? (story['checks'] as List).map((e) => e.toString()).toList()
        : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: (story['eyebrow'] ?? '').toString()),
        const SizedBox(height: 12),
        Text(
          (story['title'] ?? '').toString(),
          style: AppTypography.display(size: isMobile ? 28 : 38),
        ),
        const SizedBox(height: 14),
        Text(
          (story['paragraph1'] ?? '').toString(),
          style: AppTypography.body(size: 15),
        ),
        const SizedBox(height: 12),
        Text(
          (story['paragraph2'] ?? '').toString(),
          style: AppTypography.body(size: 15),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.only(top: 18),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.ivoryBorder)),
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Column(
                  children: checks
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: CheckListItem(text: c),
                        ),
                      )
                      .toList(),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (story['founder_signature'] ?? '').toString(),
                    style: AppTypography.script(size: 32),
                  ),
                  Text(
                    (story['founder_role'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    (story['founder_company'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Map<String, dynamic> _map(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
