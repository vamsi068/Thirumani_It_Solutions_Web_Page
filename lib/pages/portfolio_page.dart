import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/modals.dart';
import '../widgets/ui_components.dart';

class PortfolioPage extends StatefulWidget {
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String route) onNavigate;

  const PortfolioPage({
    super.key,
    required this.bundle,
    required this.onCtaAction,
    required this.onNavigate,
  });

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  String _activeCategory = 'all';
  String _searchQuery = '';
  String _sortBy = 'latest';
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final page = widget.bundle.page('portfolio');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final rawFilters = _listOfMaps(extra['filters']);
    final filters = _activePortfolioFilters(
      rawFilters,
      widget.bundle.portfolioProjects,
    );
    final homeExtra = widget.bundle.page('home')?.extraData ?? const {};
    final brandsLabel =
        (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS')
            .toString();

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    final filtered = widget.bundle.portfolioProjects.where((p) {
      final matchCat =
          _activeCategory == 'all' || p.category == _activeCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.techStack.toLowerCase().contains(q);
      final matchExtra = _showAll ||
          !p.isExtra ||
          q.isNotEmpty ||
          _activeCategory != 'all';
      return matchCat && matchQuery && matchExtra;
    }).toList();

    if (_sortBy == 'impact') {
      filtered.sort((a, b) => b.impactScore.compareTo(a.impactScore));
    } else {
      filtered.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    final hasHiddenExtras = !_showAll &&
        widget.bundle.portfolioProjects.any((p) => p.isExtra) &&
        _searchQuery.trim().isEmpty &&
        _activeCategory == 'all';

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
                              flex: 12,
                              child: _heroCopy(page, isMobile)
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .slideY(begin: 0.14, end: 0),
                            ),
                            const SizedBox(width: 44),
                            Expanded(
                              flex: 8,
                              child: _heroQuote(extra)
                                  .animate(delay: 180.ms)
                                  .fadeIn(duration: 600.ms),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heroCopy(page, isMobile),
                            const SizedBox(height: 28),
                            _heroQuote(extra),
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

        // 3. Filter Bar & Case Studies Grid
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.bundle.portfolioProjects.length > 1) ...[
                  Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: filters.map((f) {
                          final key = (f['key'] ?? 'all').toString();
                          final label = (f['label'] ?? '').toString();
                          return PillFilterButton(
                            label: label,
                            active: _activeCategory == key,
                            onTap: () => setState(() => _activeCategory = key),
                          );
                        }).toList(),
                      ),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 240,
                            child: TextField(
                              onChanged: (v) =>
                                  setState(() => _searchQuery = v),
                              decoration: InputDecoration(
                                hintText: 'Search projects...',
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: const BorderSide(
                                    color: AppColors.ivoryBorder,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(999),
                                  borderSide: const BorderSide(
                                    color: AppColors.ivoryBorder,
                                  ),
                                ),
                                fillColor: AppColors.white,
                              ),
                            ),
                          ),
                          Container(
                            width: 230,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.ivoryBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _sortBy,
                                isExpanded: true,
                                style: AppTypography.body(
                                  size: 13.5,
                                  color: AppColors.navy,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'latest',
                                    child: Text(
                                      'Sort by: Latest',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'impact',
                                    child: Text(
                                      'Sort by: Highest Impact',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _sortBy = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Showing ${filtered.length} of ${widget.bundle.portfolioProjects.length} case studies',
                      style: AppTypography.body(
                        size: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else ...[
                  const EyebrowLabel(text: 'FEATURED PROJECT'),
                  const SizedBox(height: 8),
                  Text(
                    'Tap on our featured project below to explore full website and restaurant details.',
                    style: AppTypography.body(
                      size: 14.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (filtered.length == 1) {
                      return _featuredProjectCard(
                        context,
                        filtered.first,
                        constraints.maxWidth >= 820,
                      );
                    }
                    final cols = filtered.length == 2
                        ? (constraints.maxWidth >= 700 ? 2 : 1)
                        : (constraints.maxWidth >= 980
                            ? 3
                            : (constraints.maxWidth >= 620 ? 2 : 1));
                    final cardW =
                        (constraints.maxWidth - (cols - 1) * 26) / cols;

                    return Wrap(
                      spacing: 26,
                      runSpacing: 26,
                      children: filtered.map((project) {
                        return SizedBox(
                          width: cardW,
                          child: _caseStudyCard(context, project),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 36),
                Column(
                  children: [
                    if (hasHiddenExtras)
                      LuxuryButton(
                        label: (extra['load_more_label'] ?? '').toString(),
                        variant: LuxuryButtonVariant.outline,
                        onPressed: () {
                          setState(() => _showAll = true);
                          showLuxuryToast(
                            context,
                            'Loaded additional portfolio case studies.',
                          );
                        },
                      ),
                    const SizedBox(height: 10),
                    Text(
                      (extra['load_more_caption'] ?? '').toString(),
                      style: AppTypography.body(
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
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

  Widget _heroCopy(PageContent page, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowLabel(text: page.heroEyebrow),
        const SizedBox(height: 14),
        RichHeadline(
          parts: page.heroTitleParts,
          fontSize: isMobile ? 34 : 50,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(page.heroLead, style: AppTypography.body(size: 16)),
        ),
        const SizedBox(height: 26),
        StatsRow(stats: page.heroStats),
      ],
    );
  }

  Widget _heroQuote(Map<String, dynamic> extra) {
    return Container(
      padding: const EdgeInsets.only(left: 24),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.goldBorder, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (extra['hero_quote'] ?? '').toString(),
            style: AppTypography.display(
              size: 20,
              color: AppColors.navy,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            (extra['hero_quote_author'] ?? '').toString(),
            style: AppTypography.body(
              size: 13.5,
              weight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featuredProjectCard(
    BuildContext context,
    PortfolioProject project,
    bool isWide,
  ) {
    final imageSection = Stack(
      fit: StackFit.expand,
      children: [
        AppNetworkImage(
          url: project.imageUrl,
          alignment: Alignment.topCenter,
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: project.badgeGold ? null : AppColors.navy,
              gradient: project.badgeGold ? AppColors.gradGold : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              project.badgeLabel,
              style: AppTypography.body(
                size: 11,
                weight: FontWeight.w700,
                color: project.badgeGold
                    ? AppColors.navyDeep
                    : AppColors.white,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ],
    );

    final detailsSection = Padding(
      padding: EdgeInsets.all(isWide ? 32 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            project.title,
            style: AppTypography.display(size: 30, weight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            project.subtitle,
            style: AppTypography.body(
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.goldDark,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            project.description,
            style: AppTypography.body(size: 14.5, height: 1.65),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: project.kpiGoldHighlight ? null : AppColors.ivoryWarm,
              gradient: project.kpiGoldHighlight ? AppColors.gradPromo : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: project.kpiGoldHighlight
                    ? AppColors.goldBorder
                    : AppColors.ivoryBorder,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.kpiPrimaryValue,
                        style: AppTypography.display(
                          size: 22,
                          weight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        project.kpiPrimaryLabel,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        project.kpiSecondaryValue,
                        style: AppTypography.body(
                          size: 16,
                          weight: FontWeight.w700,
                          color: AppColors.navy,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        project.kpiSecondaryLabel,
                        overflow: TextOverflow.ellipsis,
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
          ),
          const SizedBox(height: 20),
          Text(
            project.techStack,
            style: AppTypography.body(
              size: 12.5,
              weight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LuxuryButton(
                label: 'View Project Details →',
                variant: LuxuryButtonVariant.primary,
                compact: true,
                onPressed: () => _openCaseStudyModal(context, project),
              ),
              if (project.liveUrl.isNotEmpty)
                LuxuryButton(
                  label: project.category == 'webapp'
                      ? 'Open Live POS ↗'
                      : 'Visit Live Website ↗',
                  variant: LuxuryButtonVariant.gold,
                  compact: true,
                  onPressed: () => launchExternalUri(project.liveUrl),
                ),
            ],
          ),
        ],
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _openCaseStudyModal(context, project),
        child: HoverCard(
          padding: EdgeInsets.zero,
          child: isWide
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 360),
                          child: imageSection,
                        ),
                      ),
                      Expanded(flex: 10, child: detailsSection),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 230,
                      width: double.infinity,
                      child: imageSection,
                    ),
                    detailsSection,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _caseStudyCard(BuildContext context, PortfolioProject project) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _openCaseStudyModal(context, project),
        child: HoverCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 235,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(
                      url: project.imageUrl,
                      alignment: Alignment.topCenter,
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: project.badgeGold ? null : AppColors.navy,
                          gradient:
                              project.badgeGold ? AppColors.gradGold : null,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          project.badgeLabel,
                          style: AppTypography.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: project.badgeGold
                                ? AppColors.navyDeep
                                : AppColors.white,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: AppTypography.display(
                        size: 22,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      project.subtitle,
                      style: AppTypography.body(
                        size: 13,
                        weight: FontWeight.w600,
                        color: AppColors.goldDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      project.description,
                      style: AppTypography.body(size: 13.5),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: project.kpiGoldHighlight
                            ? null
                            : AppColors.ivoryWarm,
                        gradient: project.kpiGoldHighlight
                            ? AppColors.gradPromo
                            : null,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: project.kpiGoldHighlight
                              ? AppColors.goldBorder
                              : AppColors.ivoryBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.kpiPrimaryValue,
                                  style: AppTypography.display(
                                    size: 22,
                                    weight: FontWeight.w700,
                                    height: 1.05,
                                  ),
                                ),
                                Text(
                                  project.kpiPrimaryLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body(
                                    size: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  project.kpiSecondaryValue,
                                  style: AppTypography.body(
                                    size: 15,
                                    weight: FontWeight.w700,
                                    color: AppColors.navy,
                                    height: 1.15,
                                  ),
                                ),
                                Text(
                                  project.kpiSecondaryLabel,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.body(
                                    size: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.ivoryBorder),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.techStack,
                            style: AppTypography.body(
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              LuxuryButton(
                                label: 'View Project Details →',
                                variant: LuxuryButtonVariant.primary,
                                compact: true,
                                onPressed: () =>
                                    _openCaseStudyModal(context, project),
                              ),
                              if (project.liveUrl.isNotEmpty)
                                LuxuryButton(
                                  label: project.category == 'webapp'
                                      ? 'Open Live POS ↗'
                                      : 'Visit Live Website ↗',
                                  variant: LuxuryButtonVariant.gold,
                                  compact: true,
                                  onPressed: () =>
                                      launchExternalUri(project.liveUrl),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCaseStudyModal(BuildContext context, PortfolioProject project) {
    showInfoModal(
      context,
      eyebrow: 'FEATURED PROJECT',
      title: project.title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project.subtitle,
            style: AppTypography.body(
              size: 14.5,
              weight: FontWeight.w600,
              color: AppColors.goldDark,
            ),
          ),
          if (project.imageUrl.isNotEmpty) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 230,
                width: double.infinity,
                child: AppNetworkImage(
                  url: project.imageUrl,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
          ],
          if (project.restaurantDetails.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'About the Restaurant',
              style: AppTypography.display(size: 18, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              project.restaurantDetails,
              style: AppTypography.body(size: 14, height: 1.6),
            ),
          ],
          if (project.websiteHighlights.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              project.category == 'webapp'
                  ? 'About the POS Platform'
                  : 'About the Website',
              style: AppTypography.display(size: 18, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              project.websiteHighlights,
              style: AppTypography.body(size: 14, height: 1.6),
            ),
          ] else ...[
            const SizedBox(height: 14),
            Text(project.description, style: AppTypography.body(size: 14.5)),
            const SizedBox(height: 12),
            Text(
              project.caseStudyDetails,
              style: AppTypography.body(size: 14, color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppColors.gradPromo,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.goldBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.kpiPrimaryValue,
                        style: AppTypography.display(
                          size: 20,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        project.kpiPrimaryLabel,
                        style: AppTypography.body(
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        project.techStack,
                        textAlign: TextAlign.end,
                        style: AppTypography.body(
                          size: 13,
                          weight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        'Technology Stack',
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
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (project.liveUrl.isNotEmpty)
                LuxuryButton(
                  label: project.category == 'webapp'
                      ? 'Open Live POS ↗'
                      : 'Visit Live Website ↗',
                  variant: LuxuryButtonVariant.gold,
                  onPressed: () => launchExternalUri(project.liveUrl),
                ),
              LuxuryButton(
                label: 'Build Something Similar →',
                variant: LuxuryButtonVariant.primary,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onNavigate('/contact');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _activePortfolioFilters(
    List<Map<String, dynamic>> rawFilters,
    List<PortfolioProject> projects,
  ) {
    final activeCategories = projects.map((p) => p.category).toSet();
    final result = <Map<String, dynamic>>[
      {'key': 'all', 'label': 'All'},
    ];
    final seen = <String>{'all'};
    if (activeCategories.contains('website')) {
      result.add({'key': 'website', 'label': 'Websites'});
      seen.add('website');
    }
    for (final f in rawFilters) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty || seen.contains(key)) continue;
      if (activeCategories.contains(key)) {
        result.add(f);
        seen.add(key);
      }
    }
    if (activeCategories.contains('webapp') && !seen.contains('webapp')) {
      result.add({'key': 'webapp', 'label': 'Web Apps & POS'});
      seen.add('webapp');
    }
    return result;
  }
}

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}
