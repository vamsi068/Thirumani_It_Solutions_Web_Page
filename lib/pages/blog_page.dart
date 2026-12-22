import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../security/security_guard.dart';
import '../state/site_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/modals.dart';
import '../widgets/ui_components.dart';

class BlogPage extends StatefulWidget {
  final SiteController controller;
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String route) onNavigate;

  const BlogPage({
    super.key,
    required this.controller,
    required this.bundle,
    required this.onCtaAction,
    required this.onNavigate,
  });

  @override
  State<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  String _activeCategory = 'all';
  String _searchQuery = '';
  int _testimonialOffset = 0;
  final _newsletterEmailCtrl = TextEditingController();
  late final DateTime _mountedAt;
  bool _subscribing = false;

  @override
  void initState() {
    super.initState();
    _mountedAt = DateTime.now();
  }

  @override
  void dispose() {
    _newsletterEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitNewsletter() async {
    final email = _newsletterEmailCtrl.text.trim();
    final err = SecurityGuard.validateEmail(email);
    if (err != null) {
      showLuxuryToast(context, err);
      return;
    }
    setState(() => _subscribing = true);
    try {
      FormRateLimiter.checkAndRecord(
        formKey: 'newsletter',
        formMountedAt: _mountedAt,
      );
      await widget.controller.subscribeNewsletter(email);
      _newsletterEmailCtrl.clear();
      if (!mounted) return;
      showLuxuryToast(context, 'Subscribed! Welcome to Thirumani Tech Insights.');
    } catch (e) {
      if (!mounted) return;
      showLuxuryToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _subscribing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.bundle.page('blog');
    if (page == null) return const SizedBox.shrink();

    final extra = page.extraData;
    final floatingCard = _map(extra['floating_card']);
    final filters = _listOfMaps(extra['filters']);
    final articlesHeader = _map(extra['articles_header']);
    final newsletter = _map(extra['newsletter']);
    final testiHeader = _map(extra['testimonials_header']);
    final homeExtra = widget.bundle.page('home')?.extraData ?? const {};
    final brandsLabel =
        (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS')
            .toString();

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    bool matchesFilter(BlogPost post) {
      final matchCat =
          _activeCategory == 'all' || post.categorySlug == _activeCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchQ = q.isEmpty ||
          post.title.toLowerCase().contains(q) ||
          post.excerpt.toLowerCase().contains(q) ||
          post.categoryLabel.toLowerCase().contains(q) ||
          post.author.toLowerCase().contains(q);
      return matchCat && matchQ;
    }

    final standardPosts = widget.bundle.blogPosts
        .where((p) => !p.isFeatured && matchesFilter(p))
        .toList();
    final featuredPosts = widget.bundle.blogPosts
        .where((p) => p.isFeatured && matchesFilter(p))
        .toList();

    final testimonials = widget.bundle.testimonials;
    final rotatedTestimonials = testimonials.isEmpty
        ? const <TestimonialItem>[]
        : List.generate(
            testimonials.length,
            (i) => testimonials[(i + _testimonialOffset) % testimonials.length],
          );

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
                              child: _heroCopy(page, extra, isMobile)
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .slideY(begin: 0.14, end: 0),
                            ),
                            const SizedBox(width: 44),
                            Expanded(
                              flex: 9,
                              child: _heroVisual(page, floatingCard)
                                  .animate(delay: 180.ms)
                                  .fadeIn(duration: 650.ms),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heroCopy(page, extra, isMobile),
                            const SizedBox(height: 36),
                            _heroVisual(page, floatingCard),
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

        // 3. Filter Bar, Articles & Newsletter
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 24),
                  decoration: const BoxDecoration(
                    border:
                        Border(bottom: BorderSide(color: AppColors.ivoryBorder)),
                  ),
                  child: Wrap(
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
                      SizedBox(
                        width: 240,
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search articles...',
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
                    ],
                  ),
                ),
                const SizedBox(height: 30),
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
                          text: (articlesHeader['eyebrow'] ?? '').toString(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          (articlesHeader['title'] ?? '').toString(),
                          style: AppTypography.display(size: isMobile ? 28 : 38),
                        ),
                      ],
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: Text(
                        (articlesHeader['subtitle'] ?? '').toString(),
                        style: AppTypography.body(size: 14.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Top Articles Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 960
                        ? 3
                        : (constraints.maxWidth >= 600 ? 2 : 1);
                    final w = (constraints.maxWidth - (cols - 1) * 24) / cols;
                    return Wrap(
                      spacing: 24,
                      runSpacing: 24,
                      children: standardPosts.map((post) {
                        return SizedBox(
                          width: w,
                          child: _articleCard(context, post),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 26),

                // Featured Article + Newsletter Row
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 940;
                    final featuredWidget = featuredPosts.isNotEmpty
                        ? _featuredArticleCard(context, featuredPosts.first)
                        : const SizedBox.shrink();
                    final newsletterWidget = _newsletterCard(newsletter);

                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (featuredPosts.isNotEmpty) ...[
                            Expanded(flex: 2, child: featuredWidget),
                            const SizedBox(width: 24),
                          ],
                          Expanded(flex: 1, child: newsletterWidget),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        if (featuredPosts.isNotEmpty) ...[
                          featuredWidget,
                          const SizedBox(height: 24),
                        ],
                        newsletterWidget,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. Testimonials Section
        Container(
          color: AppColors.ivoryWarm,
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: Column(
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 16,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EyebrowLabel(
                          text: (testiHeader['eyebrow'] ?? '').toString(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          (testiHeader['title'] ?? '').toString(),
                          style: AppTypography.display(size: isMobile ? 28 : 38),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (testiHeader['subtitle'] ?? '').toString(),
                          style: AppTypography.body(size: 14.5),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _carouselNavBtn(
                          icon: Icons.chevron_left_rounded,
                          primary: false,
                          onTap: () {
                            if (testimonials.isEmpty) return;
                            setState(() {
                              _testimonialOffset =
                                  (_testimonialOffset - 1 + testimonials.length) %
                                      testimonials.length;
                            });
                          },
                        ),
                        const SizedBox(width: 10),
                        _carouselNavBtn(
                          icon: Icons.chevron_right_rounded,
                          primary: true,
                          onTap: () {
                            if (testimonials.isEmpty) return;
                            setState(() {
                              _testimonialOffset =
                                  (_testimonialOffset + 1) % testimonials.length;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 900
                        ? 3
                        : (constraints.maxWidth >= 600 ? 2 : 1);
                    final w = (constraints.maxWidth - (cols - 1) * 22) / cols;
                    return Wrap(
                      spacing: 22,
                      runSpacing: 22,
                      children: rotatedTestimonials.map((t) {
                        return SizedBox(
                          width: w,
                          child: HoverCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '“',
                                      style: AppTypography.display(
                                        size: 38,
                                        color: AppColors.gold,
                                        height: 0.9,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t.quote,
                                      style: AppTypography.body(size: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.goldBorder,
                                                width: 2,
                                              ),
                                            ),
                                            child: ClipOval(
                                              child: AppNetworkImage(
                                                url: t.avatarUrl,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  t.authorName,
                                                  style: AppTypography.body(
                                                    size: 14,
                                                    weight: FontWeight.w700,
                                                    color: AppColors.navy,
                                                  ),
                                                ),
                                                Text(
                                                  t.authorRole,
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
                                    Text(
                                      'T',
                                      style: AppTypography.display(
                                        size: 22,
                                        weight: FontWeight.w700,
                                        color: AppColors.goldDark,
                                      ),
                                    ),
                                  ],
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

        // 5. CTA Banner
        CtaBannerSection(banner: page.ctaBanner, onAction: widget.onCtaAction),
      ],
    );
  }

  Widget _heroCopy(
    PageContent page,
    Map<String, dynamic> extra,
    bool isMobile,
  ) {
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
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => widget.onNavigate('/'),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Text(
                  'Home',
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ),
            Text(
              '  ›  ',
              style: AppTypography.body(size: 13, color: AppColors.textMuted),
            ),
            Text(
              (extra['breadcrumb'] ?? '').toString(),
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.goldDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        StatsRow(stats: page.heroStats),
      ],
    );
  }

  Widget _heroVisual(PageContent page, Map<String, dynamic> card) {
    final avatars = (card['avatars'] is List)
        ? (card['avatars'] as List).map((e) => e.toString()).toList()
        : <String>[];

    return SizedBox(
      height: 320,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.white, width: 4),
                boxShadow: AppColors.shadowLg,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AppNetworkImage(url: page.heroImageUrl),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: -14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ivoryBorder),
                boxShadow: AppColors.shadowMd,
              ),
              child: Column(
                children: [
                  if (avatars.isNotEmpty)
                    SizedBox(
                      width: 30 + (avatars.length - 1) * 20.0,
                      height: 30,
                      child: Stack(
                        children: [
                          for (int i = 0; i < avatars.length; i++)
                            Positioned(
                              left: i * 20.0,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.white,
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
                  const SizedBox(height: 6),
                  Text(
                    (card['prefix'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    (card['bold'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    '★★★★★',
                    style: AppTypography.body(
                      size: 12,
                      color: AppColors.gold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    (card['sub'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 11,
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

  Widget _articleCard(BuildContext context, BlogPost post) {
    final saved = widget.controller.bookmarkedPostIds.contains(post.id);

    return HoverCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 195,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(url: post.imageUrl),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      post.publishedDate,
                      style: AppTypography.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      post.categoryLabel,
                      style: AppTypography.body(
                        size: 11,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'By ${post.author} • ${post.readTime}',
                  style: AppTypography.body(
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  post.title,
                  style: AppTypography.display(
                    size: 19,
                    weight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(post.excerpt, style: AppTypography.body(size: 13.5)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 12),
                  decoration: const BoxDecoration(
                    border:
                        Border(top: BorderSide(color: AppColors.ivoryBorder)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GoldLinkButton(
                        label: 'Read More →',
                        onTap: () => _openArticleModal(context, post),
                      ),
                      IconButton(
                        onPressed: () {
                          final added =
                              widget.controller.toggleBookmark(post.id);
                          showLuxuryToast(
                            context,
                            added
                                ? 'Article saved to your reading list.'
                                : 'Removed from saved articles.',
                          );
                        },
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: AppColors.goldDark,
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

  Widget _featuredArticleCard(BuildContext context, BlogPost post) {
    final isMobile = Responsive.isMobile(context);

    final thumb = SizedBox(
      height: isMobile ? 210 : 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(url: post.imageUrl),
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                post.categoryLabel,
                style: AppTypography.body(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                post.publishedDate,
                style: AppTypography.body(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final details = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Featured Article',
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColors.goldDark,
                  ),
                ),
                TextSpan(
                  text: ' • By ${post.author} • ${post.readTime}',
                  style: AppTypography.body(
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            post.title,
            style: AppTypography.display(size: 22, weight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(post.excerpt, style: AppTypography.body(size: 14)),
          const SizedBox(height: 18),
          LuxuryButton(
            label: 'Read Featured Article →',
            compact: true,
            onPressed: () => _openArticleModal(context, post),
          ),
        ],
      ),
    );

    return HoverCard(
      padding: EdgeInsets.zero,
      child: isMobile
          ? Column(children: [thumb, details])
          : Row(
              children: [
                Expanded(flex: 10, child: thumb),
                Expanded(flex: 11, child: details),
              ],
            ),
    );
  }

  Widget _newsletterCard(Map<String, dynamic> nl) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppColors.gradNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.goldBorder),
        boxShadow: AppColors.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 28,
                color: AppColors.goldLight,
              ),
              const SizedBox(height: 12),
              Text(
                (nl['title'] ?? '').toString(),
                style: AppTypography.display(
                  size: 23,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                (nl['subtitle'] ?? '').toString(),
                style: AppTypography.body(
                  size: 13.5,
                  color: AppColors.textOnDarkMuted,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newsletterEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: (nl['placeholder'] ?? '').toString(),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    LuxuryButton(
                      label: _subscribing
                          ? '...'
                          : (nl['button'] ?? 'Subscribe →').toString(),
                      variant: LuxuryButtonVariant.gold,
                      compact: true,
                      onPressed: _subscribing ? null : _submitNewsletter,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: AppColors.goldLight,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  (nl['note'] ?? '').toString(),
                  style: AppTypography.body(
                    size: 12,
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _carouselNavBtn({
    required IconData icon,
    required bool primary,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary ? AppColors.navy : AppColors.white,
            border: Border.all(
              color: primary ? AppColors.navy : AppColors.ivoryBorder,
            ),
          ),
          child: Icon(
            icon,
            color: primary ? AppColors.white : AppColors.navy,
          ),
        ),
      ),
    );
  }

  void _openArticleModal(BuildContext context, BlogPost post) {
    showInfoModal(
      context,
      eyebrow: 'THIRUMANI INSIGHTS',
      title: post.title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'By ${post.author} — ${post.publishedDate} — ${post.readTime}',
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.goldDark,
            ),
          ),
          const SizedBox(height: 14),
          Text(post.excerpt, style: AppTypography.body(size: 14.5)),
          const SizedBox(height: 12),
          Text(post.fullContent, style: AppTypography.body(size: 14.5)),
          const SizedBox(height: 22),
          LuxuryButton(
            label: 'Talk to an Expert →',
            compact: true,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onNavigate('/contact');
            },
          ),
        ],
      ),
    );
  }
}

Map<String, dynamic> _map(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}
