import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/site_models.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/ui_components.dart';

class BrandGuidePage extends StatelessWidget {
  final SiteBundle bundle;
  final void Function(String route) onNavigate;

  const BrandGuidePage({
    super.key,
    required this.bundle,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final page = bundle.page('brand-guide');
    if (page == null) return const SizedBox.shrink();

    final settings = bundle.settings;
    final extra = page.extraData;
    final versionLines = _stringList(extra['version_lines']);
    final gradientStops = _stringList(extra['signature_gradient_stops']);
    final typeScale = _listOfMaps(extra['type_scale']);
    final iconography = _listOfMaps(extra['iconography']);
    final sampleCards = _listOfMaps(extra['sample_cards']);
    final stationery = _map(extra['stationery']);
    final digitalMockup = _map(extra['digital_mockup']);
    final footerBar = _map(extra['footer_bar']);

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: PageContainer(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.ivory,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ivoryBorder),
            boxShadow: AppColors.shadowLg,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Bar
                Container(
                  padding: EdgeInsets.all(isMobile ? 24 : 38),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFDFBF7), Color(0xFFF7F3EA)],
                    ),
                    border:
                        Border(bottom: BorderSide(color: AppColors.ivoryBorder)),
                  ),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 18,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BrandLogo(
                            brandName: settings.brandName,
                            brandSub: settings.brandSub,
                            markSize: isMobile ? 46 : 60,
                            nameFontSize: isMobile ? 22 : 30,
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: EdgeInsets.only(left: isMobile ? 0 : 72),
                            child: Text(
                              settings.brandTagline,
                              style: AppTypography.body(
                                size: 12.5,
                                color: AppColors.textMuted,
                                letterSpacing: 2.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: isMobile
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(
                            page.heroEyebrow,
                            style: AppTypography.body(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: AppColors.navy,
                              letterSpacing: 2.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichHeadline(
                            parts: page.heroTitleParts,
                            fontSize: 22,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.only(right: 10),
                            decoration: const BoxDecoration(
                              border: Border(
                                right:
                                    BorderSide(color: AppColors.gold, width: 2),
                              ),
                            ),
                            child: Text(
                              versionLines.join('\n'),
                              textAlign: isMobile
                                  ? TextAlign.start
                                  : TextAlign.end,
                              style: AppTypography.body(
                                size: 11,
                                color: AppColors.textMuted,
                                letterSpacing: 1.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main Sheet Body
                Padding(
                  padding: EdgeInsets.all(isMobile ? 22 : 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Row 1: 01 Color Palette + 02 Typography
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 11,
                              child: _colorPaletteSection(
                                context,
                                gradientStops,
                              ),
                            ),
                            const SizedBox(width: 40),
                            Expanded(
                              flex: 10,
                              child: _typographySection(typeScale),
                            ),
                          ],
                        )
                      else ...[
                        _colorPaletteSection(context, gradientStops),
                        const SizedBox(height: 32),
                        _typographySection(typeScale),
                      ],

                      const Divider(height: 56),

                      // Row 2: 03 Buttons + 04 Iconography
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buttonsSection()),
                            const SizedBox(width: 40),
                            Expanded(child: _iconographySection(iconography)),
                          ],
                        )
                      else ...[
                        _buttonsSection(),
                        const SizedBox(height: 32),
                        _iconographySection(iconography),
                      ],

                      const Divider(height: 56),

                      // Row 3: 05 Cards
                      _sectionHead('05', 'CARDS'),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 820 ? 3 : 1;
                          final w =
                              (constraints.maxWidth - (cols - 1) * 22) / cols;
                          return Wrap(
                            spacing: 22,
                            runSpacing: 22,
                            children: sampleCards.map((c) {
                              final variant = (c['variant'] ?? '').toString();
                              final isNavy = variant == 'navy';
                              final isWarm = variant == 'warm';
                              return SizedBox(
                                width: w,
                                child: HoverCard(
                                  backgroundColor: isWarm
                                      ? AppColors.ivoryWarm
                                      : AppColors.white,
                                  gradient: isNavy ? AppColors.gradNavy : null,
                                  goldTopBar: variant == 'gold-top',
                                  padding: const EdgeInsets.all(26),
                                  child: Column(
                                    children: [
                                      IconBadge(
                                        icon: mapBackendIcon(
                                          (c['icon'] ?? '').toString(),
                                        ),
                                        circular: true,
                                        navy: isNavy,
                                        size: 50,
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        (c['title'] ?? '').toString(),
                                        textAlign: TextAlign.center,
                                        style: AppTypography.display(
                                          size: 20,
                                          color: isNavy
                                              ? AppColors.white
                                              : AppColors.navy,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        (c['description'] ?? '').toString(),
                                        textAlign: TextAlign.center,
                                        style: AppTypography.body(
                                          size: 13.5,
                                          color: isNavy
                                              ? AppColors.textOnDarkMuted
                                              : AppColors.textBody,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      GoldLinkButton(
                                        label: 'Learn More →',
                                        color:
                                            isNavy ? AppColors.goldLight : null,
                                        onTap: () => onNavigate('/services'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),

                      const Divider(height: 56),

                      // Row 4: 06 Logo Variations, 07 Stationery, 08 Digital Mockup
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 960 ? 3 : 1;
                          final w =
                              (constraints.maxWidth - (cols - 1) * 26) / cols;
                          return Wrap(
                            spacing: 26,
                            runSpacing: 28,
                            children: [
                              SizedBox(
                                width: w,
                                child: _logoVariationsSection(settings),
                              ),
                              SizedBox(
                                width: w,
                                child: _stationerySection(settings, stationery),
                              ),
                              SizedBox(
                                width: w,
                                child: _digitalMockupSection(
                                  settings,
                                  digitalMockup,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Footer Bar
                Container(
                  color: AppColors.navyDeep,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 22 : 40,
                    vertical: 18,
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        (footerBar['left'] ?? '').toString(),
                        style: AppTypography.display(
                          size: 13,
                          color: AppColors.textOnDark,
                          letterSpacing: 2.0,
                        ),
                      ),
                      Text(
                        (footerBar['center'] ?? '').toString(),
                        style: AppTypography.display(
                          size: 13.5,
                          fontStyle: FontStyle.italic,
                          color: AppColors.goldLight,
                        ),
                      ),
                      Text(
                        (footerBar['right'] ?? '').toString(),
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
          ),
        ),
      ),
    );
  }

  Widget _sectionHead(String num, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Text(
            num,
            style: AppTypography.display(
              size: 20,
              weight: FontWeight.w700,
              color: AppColors.goldDark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '— $title',
              style: AppTypography.display(
                size: 15,
                weight: FontWeight.w600,
                color: AppColors.navy,
                letterSpacing: 2.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _colorPaletteSection(
    BuildContext context,
    List<String> gradientStops,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('01', 'COLOR PALETTE'),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 500 ? 4 : 2;
            final w = (constraints.maxWidth - (cols - 1) * 14) / cols;
            return Wrap(
              spacing: 14,
              runSpacing: 18,
              children: bundle.brandSwatches.map((swatch) {
                return SizedBox(
                  width: w,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: swatch.hexCode));
                        showLuxuryToast(
                          context,
                          'Copied brand color ${swatch.hexCode} to clipboard.',
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 148,
                            decoration: BoxDecoration(
                              color: swatch.isGradient
                                  ? null
                                  : AppColors.parseHex(swatch.hexCode),
                              gradient: swatch.isGradient
                                  ? AppColors.gradGold
                                  : null,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.navy.withValues(alpha: 0.1),
                              ),
                            ),
                            alignment: Alignment.bottomRight,
                            padding: const EdgeInsets.all(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Copy',
                                style: AppTypography.body(
                                  size: 10.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            swatch.name,
                            style: AppTypography.display(
                              size: 15,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            swatch.hexCode.replaceAll('#', ''),
                            style: AppTypography.body(
                              size: 12,
                              weight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            swatch.usageNote,
                            style: AppTypography.body(
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            swatch.rgbText,
                            style: AppTypography.body(
                              size: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: SizedBox(
                              height: 20,
                              child: Row(
                                children: swatch.shades
                                    .map(
                                      (hex) => Expanded(
                                        child: Container(
                                          color: AppColors.parseHex(hex),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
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
        const SizedBox(height: 22),
        Text(
          'SIGNATURE GRADIENT',
          style: AppTypography.body(
            size: 11.5,
            weight: FontWeight.w700,
            color: AppColors.navy,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 24,
          decoration: BoxDecoration(
            gradient: AppColors.gradSignature,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: gradientStops
              .map(
                (stop) => Text(
                  stop,
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _typographySection(List<Map<String, dynamic>> typeScale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('02', 'TYPOGRAPHY'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Playfair Display', style: AppTypography.display(size: 20)),
                  Text('Aa', style: AppTypography.display(size: 48)),
                  Text(
                    'ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz\n0123456789',
                    style: AppTypography.display(
                      size: 11,
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Headings / Display / Luxury serif',
                    style: AppTypography.body(
                      size: 11.5,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inter',
                    style: AppTypography.body(
                      size: 20,
                      weight: FontWeight.w500,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    'Aa',
                    style: AppTypography.body(
                      size: 48,
                      weight: FontWeight.w500,
                      color: AppColors.navy,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz\n0123456789',
                    style: AppTypography.body(size: 11),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Light 300 — Regular 400 — Medium 500 — SemiBold 600 — Bold 700',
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
        const Divider(height: 32),
        ...typeScale.map((row) {
          final styleKey = (row['style'] ?? 'body').toString();
          TextStyle sampleStyle;
          switch (styleKey) {
            case 'h1':
              sampleStyle = AppTypography.display(size: 22, weight: FontWeight.w600);
              break;
            case 'h2':
              sampleStyle = AppTypography.display(size: 18);
              break;
            case 'h3':
              sampleStyle = AppTypography.body(
                size: 15,
                weight: FontWeight.w600,
                color: AppColors.navy,
              );
              break;
            case 'caption':
              sampleStyle = AppTypography.body(
                size: 11,
                weight: FontWeight.w600,
                color: AppColors.goldDark,
                letterSpacing: 2.0,
              );
              break;
            default:
              sampleStyle = AppTypography.body(size: 13);
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: 145,
                  child: Text(
                    (row['label'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    (row['size'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(
                  child: Text((row['sample'] ?? '').toString(), style: sampleStyle),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buttonsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('03', 'BUTTONS'),
        Wrap(
          spacing: 14,
          runSpacing: 16,
          children: [
            _btnDemo(
              'Primary',
              LuxuryButton(
                label: 'Get Started →',
                compact: true,
                borderRadius: 10,
                onPressed: () {},
              ),
            ),
            _btnDemo(
              'Outline',
              LuxuryButton(
                label: 'Learn More',
                variant: LuxuryButtonVariant.outline,
                compact: true,
                borderRadius: 10,
                onPressed: () {},
              ),
            ),
            _btnDemo(
              'Luxury Accent',
              LuxuryButton(
                label: 'Contact Us →',
                variant: LuxuryButtonVariant.gold,
                compact: true,
                borderRadius: 10,
                onPressed: () => onNavigate('/contact'),
              ),
            ),
            _btnDemo(
              'Disabled',
              const LuxuryButton(
                label: 'View More →',
                variant: LuxuryButtonVariant.disabled,
                compact: true,
                borderRadius: 10,
                onPressed: null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _btnDemo(String caption, Widget button) {
    return Column(
      children: [
        button,
        const SizedBox(height: 6),
        Text(
          caption,
          style: AppTypography.body(size: 11.5, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _iconographySection(List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('04', 'ICONOGRAPHY & ELEMENTS'),
        Wrap(
          spacing: 18,
          runSpacing: 16,
          children: items.map((item) {
            return Column(
              children: [
                IconBadge(
                  icon: mapBackendIcon((item['icon'] ?? '').toString()),
                  circular: true,
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  (item['label'] ?? '').toString(),
                  style: AppTypography.body(size: 12, color: AppColors.navy),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _logoVariationsSection(SiteSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('06', 'LOGO VARIATIONS'),
        _logoVarBox(
          bg: AppColors.ivoryLight,
          border: AppColors.ivoryBorder,
          nameColor: AppColors.navy,
          subColor: AppColors.goldDark,
          settings: settings,
        ),
        const SizedBox(height: 12),
        _logoVarBox(
          bg: AppColors.navy,
          border: AppColors.navy,
          nameColor: AppColors.white,
          subColor: AppColors.goldLight,
          settings: settings,
        ),
        const SizedBox(height: 12),
        _logoVarBox(
          bg: const Color(0xFFF7F2E6),
          border: AppColors.ivoryBorder,
          nameColor: AppColors.goldDark,
          subColor: AppColors.gold,
          settings: settings,
        ),
      ],
    );
  }

  Widget _logoVarBox({
    required Color bg,
    required Color border,
    required Color nameColor,
    required Color subColor,
    required SiteSettings settings,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      alignment: Alignment.center,
      child: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            settings.brandName,
            style: AppTypography.display(
              size: 19,
              weight: FontWeight.w700,
              color: nameColor,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            settings.brandSub,
            style: AppTypography.body(
              size: 11,
              weight: FontWeight.w600,
              color: subColor,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stationerySection(
    SiteSettings settings,
    Map<String, dynamic> stationery,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('07', 'STATIONERY MOCKUP'),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEFECE3), Color(0xFFE3DCCB)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Transform.rotate(
                angle: -0.06,
                child: Container(
                  width: 215,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradNavy,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: AppColors.shadowMd,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        settings.brandName,
                        style: AppTypography.display(
                          size: 17,
                          color: AppColors.goldLight,
                        ),
                      ),
                      Text(
                        settings.brandSub,
                        style: AppTypography.body(
                          size: 11,
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        settings.brandTagline,
                        style: AppTypography.body(
                          size: 9.5,
                          color: AppColors.textOnDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Transform.rotate(
                  angle: 0.04,
                  child: Container(
                    width: 215,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.ivoryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.ivoryBorder),
                      boxShadow: AppColors.shadowMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.addressLine1,
                          style: AppTypography.display(
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${stationery['website'] ?? ''}\n${stationery['email'] ?? ''}\n${stationery['phone'] ?? ''}\n${stationery['city'] ?? ''}',
                          style: AppTypography.body(
                            size: 11,
                            color: AppColors.textBody,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _digitalMockupSection(
    SiteSettings settings,
    Map<String, dynamic> mockup,
  ) {
    final metrics = _listOfMaps(mockup['metrics']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHead('08', 'DIGITAL MOCKUP'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.ivoryLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.ivoryBorder),
            boxShadow: AppColors.shadowSm,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  color: AppColors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        settings.brandName,
                        style: AppTypography.display(
                          size: 11,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Home  Services  About  Contact',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Get a Quote',
                          style: AppTypography.body(
                            size: 9.5,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.ivoryLight,
                        AppColors.ivoryWarm,
                        AppColors.navy,
                      ],
                      stops: [0.0, 0.58, 1.0],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (mockup['headline'] ?? '').toString(),
                        style: AppTypography.display(
                          size: 17,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        (mockup['subtitle'] ?? '').toString(),
                        style: AppTypography.body(size: 10.5),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.royal,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Explore Services',
                              style: AppTypography.body(
                                size: 9.5,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.navy),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Our Approach',
                              style: AppTypography.body(
                                size: 9.5,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  color: AppColors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: metrics.map((m) {
                      return Column(
                        children: [
                          Text(
                            (m['value'] ?? '').toString(),
                            style: AppTypography.display(
                              size: 13,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            (m['label'] ?? '').toString(),
                            style: AppTypography.body(
                              size: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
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

Map<String, dynamic> _map(dynamic raw) =>
    raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

List<String> _stringList(dynamic raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e.toString()).toList();
}
