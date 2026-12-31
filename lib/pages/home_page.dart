import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/tilt_card.dart';
import '../widgets/ui_components.dart';

class HomePage extends StatefulWidget {
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String route) onNavigate;
  final void Function(String? presetService) onOpenQuote;

  const HomePage({
    super.key,
    required this.bundle,
    required this.onCtaAction,
    required this.onNavigate,
    required this.onOpenQuote,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedPortfolioTab = 'all';

  @override
  Widget build(BuildContext context) {
    final page = widget.bundle.page('home');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final socialProof = _map(extra['social_proof']);
    final heroCards = _map(extra['hero_cards']);
    final servicesSection = _map(extra['services_section']);
    final aboutSection = _map(extra['about_section']);
    final portfolioSection = _map(extra['portfolio_section']);
    final brandsLabel = (extra['brands_label'] ?? '').toString();

    final homeServices =
        widget.bundle.services.where((s) => s.showOnHome).toList();
    final featuredPortfolio =
        widget.bundle.portfolioProjects.where((p) => p.isHomeFeatured).toList();
    final filteredPortfolio = _selectedPortfolioTab == 'all'
        ? featuredPortfolio
        : featuredPortfolio
            .where((p) => p.homeCategory == _selectedPortfolioTab)
            .toList();

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. 3D Animated Hero Section (Supabase-driven with floating 3D orbs & tilt)
        ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedBg(dark: true)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: isMobile ? 42 : 62),
                child: PageContainer(
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 11,
                              child: _buildHeroCopy(page, socialProof, isMobile),
                            ),
                            const SizedBox(width: 44),
                            Expanded(
                              flex: 9,
                              child: _buildHeroVisual(page, heroCards, isMobile),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeroCopy(page, socialProof, isMobile),
                            const SizedBox(height: 36),
                            _buildHeroVisual(page, heroCards, isMobile),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        // 2. Trusted Brands Strip
        TrustedBrandsStrip(
          brands: widget.bundle.trustedBrands,
          label: brandsLabel,
        ),

        // 3. Our Services Section
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EyebrowLabel(
                            text: (servicesSection['eyebrow'] ?? '').toString(),
                          ),
                          const SizedBox(height: 12),
                          RichHeadline(
                            parts: _titleParts(servicesSection['title_parts']),
                            fontSize: isMobile ? 30 : 40,
                          ),
                        ],
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (servicesSection['subtitle'] ?? '').toString(),
                            style: AppTypography.body(size: 15),
                          ),
                          const SizedBox(height: 10),
                          GoldLinkButton(
                            label: (servicesSection['link_label'] ?? '')
                                .toString(),
                            onTap: () => widget.onNavigate('/services'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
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
                      children: homeServices.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final service = entry.value;
                        return SizedBox(
                          width: cardW,
                          child: HoverCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconBadge(icon: mapBackendIcon(service.iconKey)),
                                const SizedBox(height: 18),
                                Text(
                                  service.title,
                                  style: AppTypography.display(
                                    size: 20,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  service.shortDescription,
                                  style: AppTypography.body(size: 14),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: service.tags
                                      .map(
                                        (tag) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.ivoryWarm,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: AppColors.ivoryBorder,
                                            ),
                                          ),
                                          child: Text(
                                            tag,
                                            style: AppTypography.body(
                                              size: 11.5,
                                              weight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 18),
                                GoldLinkButton(
                                  label: 'Learn more →',
                                  onTap: () => widget.onNavigate('/services'),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: (100 * idx).ms)
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.18, end: 0);
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. About Thirumani Split Section
        Container(
          color: AppColors.ivoryWarm,
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: _buildAboutMedia(aboutSection)),
                      const SizedBox(width: 54),
                      Expanded(child: _buildAboutCopy(aboutSection, isMobile)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAboutMedia(aboutSection),
                      const SizedBox(height: 36),
                      _buildAboutCopy(aboutSection, isMobile),
                    ],
                  ),
          ),
        ),

        // 5. Portfolio Header + Tabs
        Padding(
          padding: const EdgeInsets.only(top: 44, bottom: 24),
          child: PageContainer(
            child: Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EyebrowLabel(
                      text: (portfolioSection['eyebrow'] ?? '').toString(),
                    ),
                    const SizedBox(height: 10),
                    RichHeadline(
                      parts: _titleParts(portfolioSection['title_parts']),
                      fontSize: isMobile ? 30 : 38,
                    ),
                  ],
                ),
                if (featuredPortfolio.length > 1)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _homePortfolioTabs(
                      _listOfMaps(portfolioSection['tabs']),
                      featuredPortfolio,
                    ).map((tab) {
                      final key = (tab['key'] ?? 'all').toString();
                      final label = (tab['label'] ?? '').toString();
                      return PillFilterButton(
                        label: label,
                        active: _selectedPortfolioTab == key,
                        onTap: () => setState(() => _selectedPortfolioTab = key),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),

        // 6. Portfolio Navy Band with 3D Animated Orbs
        ClipRect(
          child: Stack(
            children: [
              const Positioned.fill(child: AnimatedBg(dark: true)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 46),
                child: PageContainer(
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 240,
                              child: _buildPortfolioBandIntro(portfolioSection),
                            ),
                            const SizedBox(width: 28),
                            Expanded(
                              child: _buildPortfolioMiniGrid(filteredPortfolio),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPortfolioBandIntro(portfolioSection),
                            const SizedBox(height: 24),
                            _buildPortfolioMiniGrid(filteredPortfolio),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),

        // 7. Process Strip
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 44),
          child: PageContainer(
            child: ProcessStrip(steps: widget.bundle.processSteps),
          ),
        ),

        // 8. CTA Banner
        CtaBannerSection(
          banner: page.ctaBanner,
          onAction: widget.onCtaAction,
        ),
      ],
    );
  }

  Widget _buildHeroCopy(
    PageContent page,
    Map<String, dynamic> socialProof,
    bool isMobile,
  ) {
    final avatars = (socialProof['avatars'] is List)
        ? (socialProof['avatars'] as List).map((e) => e.toString()).toList()
        : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.heroEyebrow, onDark: true)
            .animate()
            .fadeIn(duration: 500.ms)
            .slideX(begin: -0.1, end: 0),
        const SizedBox(height: 14),
        RichHeadline(
          parts: page.heroTitleParts,
          fontSize: isMobile ? 34 : 52,
          onDark: true,
        ).animate(delay: 120.ms).fadeIn(duration: 700.ms).slideY(begin: 0.25, end: 0),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            page.heroLead,
            style: AppTypography.body(
              size: 16,
              color: AppColors.textOnDarkMuted,
            ),
          ),
        ).animate(delay: 260.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 26),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            if (page.heroPrimaryCta != null)
              LuxuryButton(
                label: page.heroPrimaryCta!.label,
                variant: LuxuryButtonVariant.gold,
                onPressed: () => widget.onCtaAction(page.heroPrimaryCta!),
              ),
            if (page.heroSecondaryCta != null)
              LuxuryButton(
                label: page.heroSecondaryCta!.label,
                variant: LuxuryButtonVariant.outlineLight,
                leadingIcon: Icons.play_circle_outline_rounded,
                onPressed: () => widget.onCtaAction(page.heroSecondaryCta!),
              ),
          ],
        )
            .animate(delay: 400.ms)
            .fadeIn(duration: 550.ms)
            .scale(begin: const Offset(0.92, 0.92), end: const Offset(1, 1)),
        const SizedBox(height: 28),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (avatars.isNotEmpty)
              SizedBox(
                width: 38 + (avatars.length - 1) * 26.0,
                height: 38,
                child: Stack(
                  children: [
                    for (int i = 0; i < avatars.length; i++)
                      Positioned(
                        left: i * 26.0,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.goldLight,
                              width: 2,
                            ),
                          ),
                          child: ClipOval(
                            child: AppNetworkImage(url: avatars[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '★★★★★',
                  style: AppTypography.body(
                    size: 14,
                    color: AppColors.goldLight,
                    letterSpacing: 2,
                    height: 1.1,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${socialProof['rating_bold'] ?? ''} ',
                        style: AppTypography.body(
                          size: 12.5,
                          weight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                      TextSpan(
                        text: (socialProof['rating_text'] ?? '').toString(),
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
            Container(
              width: 1,
              height: 32,
              color: AppColors.gold.withValues(alpha: 0.35),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (socialProof['trust_line1'] ?? '').toString(),
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.white,
                    height: 1.35,
                  ),
                ),
                Text(
                  (socialProof['trust_line2'] ?? '')
                      .toString()
                      .replaceAll(' & globally', ''),
                  style: AppTypography.body(
                    size: 12.5,
                    color: AppColors.textOnDarkMuted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ],
        ).animate(delay: 520.ms).fadeIn(duration: 600.ms),
      ],
    );
  }

  Widget _buildHeroVisual(
    PageContent page,
    Map<String, dynamic> heroCards,
    bool isMobile,
  ) {
    return SizedBox(
      height: isMobile ? 320 : 390,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Navy decorative blob
          Positioned(
            right: 0,
            bottom: 0,
            width: isMobile ? 220 : 340,
            height: isMobile ? 200 : 280,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.gradNavy,
                borderRadius: BorderRadius.circular(140),
              ),
            ),
          ),
          // Main 3D tilt hero photo (Positioned is direct child of Stack)
          Positioned(
            left: isMobile ? 0 : 18,
            right: isMobile ? 0 : 28,
            top: 24,
            bottom: 24,
            child: TiltCard(
              borderRadius: 20,
              maxTilt: 0.22,
              hoverScale: 1.02,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.55),
                    width: 3,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: AppNetworkImage(url: page.heroImageUrl),
                ),
              ),
            ).animate(delay: 150.ms).fadeIn(duration: 500.ms).scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),
          ),
          // Floating Mobile App Mockup (levitating in 3D, Positioned is direct child)
          if (!isMobile)
            Positioned(
              top: 0,
              right: 6,
              width: 168,
              child: RepaintBoundary(
                child: TiltCard(
                  borderRadius: 22,
                  maxTilt: 0.24,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.gold, width: 2.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: AppColors.gradNavy,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (heroCards['phone_brand'] ?? '').toString(),
                                style: AppTypography.body(
                                  size: 9.5,
                                  weight: FontWeight.w600,
                                  color: AppColors.goldLight,
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                (heroCards['phone_greeting'] ?? '').toString(),
                                style: AppTypography.display(
                                  size: 13.5,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          (heroCards['phone_chart_title'] ?? '').toString(),
                          style: AppTypography.body(
                            size: 10,
                            weight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 46,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [0.38, 0.64, 0.52, 0.82, 0.95]
                                .asMap()
                                .entries
                                .map((entry) {
                              return Expanded(
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  height: 46 * entry.value,
                                  decoration: BoxDecoration(
                                    color: entry.key.isOdd
                                        ? AppColors.gold
                                        : AppColors.navy,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              (heroCards['phone_metric_label'] ?? '').toString(),
                              style: AppTypography.body(
                                size: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              (heroCards['phone_metric_value'] ?? '').toString(),
                              style: AppTypography.body(
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: 0,
                    end: -8,
                    duration: 2800.ms,
                    curve: Curves.easeInOut,
                  ),
            ),
          // Floating Dev Stack Card (levitating, Positioned is direct child)
          Positioned(
            left: 0,
            bottom: isMobile ? 10 : 48,
            child: RepaintBoundary(
              child: _floatingGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '</>',
                          style: AppTypography.body(
                            size: 15,
                            weight: FontWeight.w800,
                            color: AppColors.goldDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          (heroCards['left_title'] ?? '').toString(),
                          style: AppTypography.body(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      (heroCards['left_sub'] ?? '').toString(),
                      style: AppTypography.body(
                        size: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(
                  begin: 0,
                  end: 7,
                  duration: 3400.ms,
                  curve: Curves.easeInOut,
                ),
          ),
          // Floating Satisfaction Card (levitating, Positioned is direct child)
          if (!isMobile)
            Positioned(
              right: 0,
              bottom: 6,
              child: RepaintBoundary(
                child: _floatingGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const IconBadge(
                            icon: Icons.verified_user_outlined,
                            size: 32,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (heroCards['right_title'] ?? '').toString(),
                                style: AppTypography.body(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: AppColors.navy,
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                (heroCards['right_sub'] ?? '').toString(),
                                style: AppTypography.body(
                                  size: 11,
                                  color: AppColors.textMuted,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      CustomPaint(
                        size: const Size(140, 22),
                        painter: _SparklinePainter(),
                      ),
                    ],
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: 0,
                    end: -7,
                    duration: 3800.ms,
                    curve: Curves.easeInOut,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildAboutMedia(Map<String, dynamic> aboutSection) {
    return SizedBox(
      height: 360,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AppNetworkImage(
                url: (aboutSection['image_url'] ?? '').toString(),
              ),
            ),
          ),
          Positioned(
            left: -8,
            bottom: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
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
                    (aboutSection['exp_value'] ?? '').toString(),
                    style: AppTypography.display(
                      size: 32,
                      weight: FontWeight.w700,
                      color: AppColors.goldLight,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (aboutSection['exp_label'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.textOnDarkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: _floatingGlassCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(
                    icon: Icons.emoji_events_outlined,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (aboutSection['award_value'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 15,
                          weight: FontWeight.w700,
                          color: AppColors.navy,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        (aboutSection['award_label'] ?? '').toString(),
                        style: AppTypography.body(
                          size: 11.5,
                          color: AppColors.textMuted,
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

  Widget _buildAboutCopy(Map<String, dynamic> aboutSection, bool isMobile) {
    final metrics = _listOfMaps(aboutSection['metrics'])
        .map(StatItem.fromJson)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: (aboutSection['eyebrow'] ?? '').toString()),
        const SizedBox(height: 12),
        RichHeadline(
          parts: _titleParts(aboutSection['title_parts']),
          fontSize: isMobile ? 30 : 38,
        ),
        const SizedBox(height: 14),
        Text(
          (aboutSection['body'] ?? '').toString(),
          style: AppTypography.body(size: 15),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: const BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: AppColors.ivoryBorder),
            ),
          ),
          child: Wrap(
            spacing: 28,
            runSpacing: 14,
            children: metrics.map((m) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: m.value,
                          style: AppTypography.display(
                            size: 28,
                            weight: FontWeight.w700,
                          ),
                        ),
                        if (m.suffix.isNotEmpty)
                          TextSpan(
                            text: m.suffix,
                            style: AppTypography.display(
                              size: 28,
                              weight: FontWeight.w700,
                              color: AppColors.goldDark,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    m.label,
                    style: AppTypography.body(
                      size: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GoldLinkButton(
              label: (aboutSection['link_label'] ?? '').toString(),
              fontSize: 15,
              onTap: () => widget.onNavigate('/about'),
            ),
            Text(
              (aboutSection['signature'] ?? '').toString(),
              style: AppTypography.script(size: 32),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPortfolioBandIntro(Map<String, dynamic> portfolioSection) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(
          text: (portfolioSection['band_eyebrow'] ?? '').toString(),
          onDark: true,
        ),
        const SizedBox(height: 12),
        RichHeadline(
          parts: _titleParts(portfolioSection['band_title_parts']),
          fontSize: 28,
          onDark: true,
        ),
        const SizedBox(height: 12),
        Text(
          (portfolioSection['band_desc'] ?? '').toString(),
          style: AppTypography.body(
            size: 13.5,
            color: AppColors.textOnDarkMuted,
          ),
        ),
        const SizedBox(height: 20),
        LuxuryButton(
          label: (portfolioSection['band_cta'] ?? '').toString(),
          variant: LuxuryButtonVariant.gold,
          compact: true,
          onPressed: () => widget.onNavigate('/portfolio'),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _homePortfolioTabs(
    List<Map<String, dynamic>> rawTabs,
    List<PortfolioProject> items,
  ) {
    final activeCategories = items.map((p) => p.homeCategory).toSet();
    final tabs = <Map<String, dynamic>>[
      {'key': 'all', 'label': 'All'},
    ];
    final seen = <String>{'all'};
    for (final tab in rawTabs) {
      final key = (tab['key'] ?? '').toString();
      if (key.isEmpty || seen.contains(key)) continue;
      if (activeCategories.contains(key)) {
        tabs.add(tab);
        seen.add(key);
      }
    }
    if (activeCategories.contains('webapp') && !seen.contains('webapp')) {
      tabs.add({'key': 'webapp', 'label': 'Web Apps & POS'});
      seen.add('webapp');
    }
    return tabs;
  }

  Widget _buildPortfolioMiniGrid(List<PortfolioProject> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSingle = items.length == 1;
        final isPair = items.length == 2;
        final cols = isSingle
            ? 1
            : (isPair
                ? (constraints.maxWidth >= 560 ? 2 : 1)
                : (constraints.maxWidth >= 820
                    ? 4
                    : (constraints.maxWidth >= 480 ? 2 : 1)));
        final cardW = isSingle
            ? (constraints.maxWidth > 460 ? 460.0 : constraints.maxWidth)
            : (constraints.maxWidth - (cols - 1) * 16) / cols;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: items.map((project) {
            return SizedBox(
              width: cardW,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => widget.onNavigate('/portfolio'),
                  child: HoverCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: isSingle ? 210 : (isPair ? 185 : 148),
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AppNetworkImage(
                                url: project.imageUrl,
                                alignment: Alignment.topCenter,
                              ),
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        project.badgeGold ? null : AppColors.navy,
                                    gradient: project.badgeGold
                                        ? AppColors.gradGold
                                        : null,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    project.badgeLabel,
                                    style: AppTypography.body(
                                      size: 10,
                                      weight: FontWeight.w700,
                                      color: project.badgeGold
                                          ? AppColors.navyDeep
                                          : AppColors.white,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.title,
                                style: AppTypography.display(
                                  size: isSingle ? 20 : 17,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                project.subtitle,
                                style: AppTypography.body(
                                  size: isSingle ? 13 : 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              if (project.liveUrl.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                GoldLinkButton(
                                  label: project.category == 'webapp'
                                      ? 'Open Live POS ↗'
                                      : 'Visit Live Website ↗',
                                  fontSize: 12.5,
                                  onTap: () =>
                                      launchExternalUri(project.liveUrl),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _floatingGlassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ivoryBorder),
        boxShadow: AppColors.shadowMd,
      ),
      child: child,
    );
  }
}

class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, size.height * 0.85)
      ..lineTo(size.width * 0.17, size.height * 0.62)
      ..lineTo(size.width * 0.33, size.height * 0.75)
      ..lineTo(size.width * 0.51, size.height * 0.42)
      ..lineTo(size.width * 0.70, size.height * 0.50)
      ..lineTo(size.width * 0.98, size.height * 0.12);
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Map<String, dynamic> _map(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

List<TitlePart> _titleParts(dynamic raw) =>
    _listOfMaps(raw).map(TitlePart.fromJson).toList();
