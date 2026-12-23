import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../state/site_controller.dart';
import '../theme/app_theme.dart';
import 'brand_logo.dart';
import 'modals.dart';
import 'ui_components.dart';

/// Persistent Site Shell wrapping every single page with the EXACT SAME
/// sticky Header and dark-navy Footer loaded dynamically from Supabase `site_settings`.
class SiteShell extends StatefulWidget {
  final SiteController controller;
  final SiteBundle bundle;
  final ScrollController scrollController;
  final Widget body;

  const SiteShell({
    super.key,
    required this.controller,
    required this.bundle,
    required this.scrollController,
    required this.body,
  });

  @override
  State<SiteShell> createState() => _SiteShellState();
}

class _SiteShellState extends State<SiteShell> {
  bool _mobileMenuOpen = false;
  bool _headerElevated = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  void _handleScroll() {
    final elevated = widget.scrollController.hasClients &&
        widget.scrollController.offset > 14;
    if (elevated != _headerElevated) {
      setState(() => _headerElevated = elevated);
    }
  }

  void _navigateTo(String route) {
    setState(() => _mobileMenuOpen = false);
    widget.controller.navigate(route);
    if (widget.scrollController.hasClients) {
      widget.scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.bundle.settings;
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Column(
        children: [
          // Shared Sticky Site Header (identical on all pages)
          _SharedHeader(
            settings: settings,
            currentRoute: widget.controller.currentRoute,
            elevated: _headerElevated,
            isDesktop: isDesktop,
            mobileMenuOpen: _mobileMenuOpen,
            onNavigate: _navigateTo,
            onToggleMobileMenu: () =>
                setState(() => _mobileMenuOpen = !_mobileMenuOpen),
            onOpenQuote: () => showQuoteModal(
              context,
              controller: widget.controller,
              settings: settings,
              presetService: 'Web Development',
            ),
          ),
          // Mobile Navigation Dropdown
          if (!isDesktop && _mobileMenuOpen)
            _MobileNavDrawer(
              settings: settings,
              currentRoute: widget.controller.currentRoute,
              onNavigate: _navigateTo,
            ),
          // Main Scrollable Page Body + Shared Site Footer (instant zero-jank route switch)
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: ValueKey(widget.controller.currentRoute),
                    child: widget.body,
                  ),
                  // Shared Site Footer (identical on all pages)
                  _SharedFooter(
                    settings: settings,
                    onNavigate: _navigateTo,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SharedHeader extends StatelessWidget {
  final SiteSettings settings;
  final String currentRoute;
  final bool elevated;
  final bool isDesktop;
  final bool mobileMenuOpen;
  final void Function(String route) onNavigate;
  final VoidCallback onToggleMobileMenu;
  final VoidCallback onOpenQuote;

  const _SharedHeader({
    required this.settings,
    required this.currentRoute,
    required this.elevated,
    required this.isDesktop,
    required this.mobileMenuOpen,
    required this.onNavigate,
    required this.onToggleMobileMenu,
    required this.onOpenQuote,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 78,
      decoration: BoxDecoration(
        color: AppColors.ivoryLight.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.ivoryBorder),
        ),
        boxShadow: elevated
            ? const [
                BoxShadow(
                  color: Color(0x140F1B3D),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: PageContainer(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            BrandLogo(
              brandName: settings.brandName,
              brandSub: settings.brandSub,
              markSize: isMobile ? 34 : 40,
              nameFontSize: isMobile ? 17 : 20,
              onTap: () => onNavigate('/'),
            ),
            if (isDesktop)
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: settings.navLinks
                        .map(
                          (link) => _NavLinkButton(
                            label: link.label,
                            active: currentRoute == link.route,
                            onTap: () => onNavigate(link.route),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (MediaQuery.sizeOf(context).width >= 1260 &&
                    settings.phoneDisplay.isNotEmpty) ...[
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => launchExternalUri(settings.phoneHref),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.ivory,
                              border: Border.all(color: AppColors.goldBorder),
                            ),
                            child: const Icon(
                              Icons.phone_outlined,
                              size: 16,
                              color: AppColors.goldDark,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            settings.phoneDisplay,
                            style: AppTypography.body(
                              size: 13.5,
                              weight: FontWeight.w600,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                ],
                if (!isMobile || MediaQuery.sizeOf(context).width >= 420)
                  LuxuryButton(
                    label: settings.ctaHeaderLabel,
                    compact: true,
                    onPressed: onOpenQuote,
                  ),
                if (!isDesktop) ...[
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: onToggleMobileMenu,
                    icon: Icon(
                      mobileMenuOpen ? Icons.close_rounded : Icons.menu_rounded,
                      color: AppColors.navy,
                    ),
                    style: IconButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.ivoryBorder),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLinkButton extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLinkButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  State<_NavLinkButton> createState() => _NavLinkButtonState();
}

class _NavLinkButtonState extends State<_NavLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppTypography.body(
                  size: 14.5,
                  weight: highlighted ? FontWeight.w600 : FontWeight.w500,
                  color: highlighted ? AppColors.navy : AppColors.textBody,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 2,
                width: highlighted ? 26 : 0,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavDrawer extends StatelessWidget {
  final SiteSettings settings;
  final String currentRoute;
  final void Function(String route) onNavigate;

  const _MobileNavDrawer({
    required this.settings,
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.ivoryBorder)),
        boxShadow: AppColors.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...settings.navLinks.map((link) {
            final active = currentRoute == link.route;
            return InkWell(
              onTap: () => onNavigate(link.route),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Text(
                      link.label,
                      style: AppTypography.body(
                        size: 15,
                        weight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? AppColors.navy : AppColors.textBody,
                      ),
                    ),
                    if (active) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const Divider(height: 20),
          InkWell(
            onTap: () => launchExternalUri(settings.phoneHref),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    size: 17,
                    color: AppColors.goldDark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    settings.phoneDisplay,
                    style: AppTypography.body(
                      size: 14,
                      weight: FontWeight.w600,
                      color: AppColors.navy,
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
}

class _SharedFooter extends StatelessWidget {
  final SiteSettings settings;
  final void Function(String route) onNavigate;

  const _SharedFooter({
    required this.settings,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 28),
      decoration: const BoxDecoration(
        color: AppColors.navyDeep,
        border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: PageContainer(
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 960 ? 4 : (w >= 620 ? 2 : 1);
                final colWidth = (w - (cols - 1) * 32) / cols;

                return Wrap(
                  spacing: 32,
                  runSpacing: 32,
                  children: [
                    // Column 1: Brand + Description + Socials
                    SizedBox(
                      width: colWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BrandLogo(
                            brandName: settings.brandName,
                            brandSub: settings.brandSub,
                            onDark: true,
                            onTap: () => onNavigate('/'),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            settings.footerDescription,
                            style: AppTypography.body(
                              size: 13.5,
                              color: AppColors.textOnDarkMuted,
                            ),
                          ),
                          if (settings.socialLinks.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: settings.socialLinks
                                  .map((s) => _SocialCircleButton(social: s))
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Column 2: Quick Links
                    SizedBox(
                      width: colWidth,
                      child: _FooterLinkColumn(
                        title: 'Quick Links',
                        links: settings.footerQuickLinks,
                        onNavigate: onNavigate,
                      ),
                    ),
                    // Column 3: Our Services
                    SizedBox(
                      width: colWidth,
                      child: _FooterLinkColumn(
                        title: 'Our Services',
                        links: settings.footerServiceLinks,
                        onNavigate: onNavigate,
                      ),
                    ),
                    // Column 4: Get in Touch
                    SizedBox(
                      width: colWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Get in Touch',
                            style: AppTypography.display(
                              size: 17,
                              weight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${settings.addressLine1}\n${settings.addressLine2}',
                            style: AppTypography.body(
                              size: 13.5,
                              color: AppColors.textOnDarkMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FooterTextLink(
                            label: settings.phoneDisplay,
                            onTap: () => launchExternalUri(settings.phoneHref),
                          ),
                          const SizedBox(height: 8),
                          _FooterTextLink(
                            label: settings.emailPrimary,
                            onTap: () => launchExternalUri(
                              'mailto:${settings.emailPrimary}',
                            ),
                          ),
                          const SizedBox(height: 12),
                          GoldLinkButton(
                            label: 'Contact Us →',
                            color: AppColors.goldLight,
                            onTap: () => onNavigate('/contact'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 40),
            Divider(color: AppColors.ivory.withValues(alpha: 0.14)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  settings.copyrightText,
                  style: AppTypography.body(
                    size: 12.5,
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: settings.footerBottomLinks
                      .map(
                        (link) => _FooterTextLink(
                          label: link.label,
                          onTap: () => onNavigate(link.route),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLinkColumn extends StatelessWidget {
  final String title;
  final List<NavLinkItem> links;
  final void Function(String route) onNavigate;

  const _FooterLinkColumn({
    required this.title,
    required this.links,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.display(
            size: 17,
            weight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...links.map(
          (link) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FooterTextLink(
              label: link.label,
              onTap: () => onNavigate(link.route),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterTextLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterTextLink({required this.label, required this.onTap});

  @override
  State<_FooterTextLink> createState() => _FooterTextLinkState();
}

class _FooterTextLinkState extends State<_FooterTextLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: AppTypography.body(
            size: 13.5,
            color: _hovered ? AppColors.goldLight : AppColors.textOnDarkMuted,
          ),
        ),
      ),
    );
  }
}

class _SocialCircleButton extends StatefulWidget {
  final SocialLinkItem social;

  const _SocialCircleButton({required this.social});

  @override
  State<_SocialCircleButton> createState() => _SocialCircleButtonState();
}

class _SocialCircleButtonState extends State<_SocialCircleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => launchExternalUri(widget.social.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _hovered ? AppColors.gold : Colors.transparent,
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.45),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.social.code,
            style: AppTypography.body(
              size: 12.5,
              weight: FontWeight.w700,
              color: _hovered ? AppColors.navyDeep : AppColors.goldLight,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
