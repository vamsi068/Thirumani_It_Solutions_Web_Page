import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/site_models.dart';
import '../security/security_guard.dart';
import '../theme/app_theme.dart';
import 'animated_bg.dart';
import 'tilt_card.dart';

Future<void> launchExternalUri(String rawUrl) async {
  if (!SecurityGuard.isSafeExternalUrl(rawUrl)) return;
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {}
}

void showLuxuryToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTypography.body(size: 14, color: AppColors.white),
        ),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.gold),
        ),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 3),
      ),
    );
}

IconData mapBackendIcon(String key) {
  switch (key.toLowerCase()) {
    case 'code':
      return Icons.code_rounded;
    case 'smartphone':
    case 'mobile':
      return Icons.smartphone_rounded;
    case 'palette':
    case 'design':
      return Icons.palette_outlined;
    case 'cloud':
      return Icons.cloud_outlined;
    case 'bar_chart':
    case 'analytics':
      return Icons.bar_chart_rounded;
    case 'settings':
      return Icons.settings_outlined;
    case 'shopping_bag':
      return Icons.shopping_bag_outlined;
    case 'diamond':
      return Icons.diamond_outlined;
    case 'location':
      return Icons.location_on_outlined;
    case 'globe':
      return Icons.public_rounded;
    case 'target':
      return Icons.track_changes_rounded;
    case 'eye':
      return Icons.visibility_outlined;
    case 'handshake':
      return Icons.handshake_outlined;
    case 'lightbulb':
      return Icons.lightbulb_outline_rounded;
    case 'star':
      return Icons.star_outline_rounded;
    case 'users':
      return Icons.groups_outlined;
    case 'shield':
      return Icons.verified_user_outlined;
    case 'headset':
      return Icons.headset_mic_outlined;
    case 'clock':
    case 'timer':
      return Icons.schedule_rounded;
    case 'lock':
      return Icons.lock_outline_rounded;
    case 'monitor':
      return Icons.monitor_outlined;
    case 'briefcase':
      return Icons.work_outline_rounded;
    case 'sparkles':
      return Icons.auto_awesome_outlined;
    case 'trending':
      return Icons.trending_up_rounded;
    case 'award':
      return Icons.workspace_premium_outlined;
    default:
      return Icons.star_border_rounded;
  }
}

class PageContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const PageContainer({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: hPad),
          child: child,
        ),
      ),
    );
  }
}

class EyebrowLabel extends StatelessWidget {
  final String text;
  final bool onDark;
  final bool centered;

  const EyebrowLabel({
    super.key,
    required this.text,
    this.onDark = false,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment:
          centered ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Container(width: 24, height: 1.5, color: AppColors.gold),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            style: AppTypography.body(
              size: 12,
              weight: FontWeight.w600,
              color: onDark ? AppColors.goldLight : AppColors.goldDark,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ],
    );
  }
}

class EyebrowPill extends StatelessWidget {
  final String text;

  const EyebrowPill({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.goldBorder),
      ),
      child: Text(
        text,
        style: AppTypography.body(
          size: 11.5,
          weight: FontWeight.w600,
          color: AppColors.goldDark,
          letterSpacing: 1.8,
        ),
      ),
    );
  }
}

class RichHeadline extends StatelessWidget {
  final List<TitlePart> parts;
  final double fontSize;
  final bool onDark;
  final TextAlign textAlign;

  const RichHeadline({
    super.key,
    required this.parts,
    this.fontSize = 46,
    this.onDark = false,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = onDark ? AppColors.white : AppColors.navy;
    final accentColor = onDark ? AppColors.goldLight : AppColors.goldDark;

    final spans = <InlineSpan>[];
    for (final part in parts) {
      spans.add(
        TextSpan(
          text: part.newline ? '${part.text}\n' : part.text,
          style: AppTypography.display(
            size: fontSize,
            weight: FontWeight.w600,
            color: part.italic ? accentColor : baseColor,
            fontStyle: part.italic ? FontStyle.italic : FontStyle.normal,
            height: 1.16,
          ),
        ),
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
    );
  }
}

enum LuxuryButtonVariant { primary, gold, outline, outlineLight, disabled }

class LuxuryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final LuxuryButtonVariant variant;
  final IconData? leadingIcon;
  final bool compact;
  final bool fullWidth;
  final double borderRadius;

  const LuxuryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LuxuryButtonVariant.primary,
    this.leadingIcon,
    this.compact = false,
    this.fullWidth = false,
    this.borderRadius = 999,
  });

  @override
  State<LuxuryButton> createState() => _LuxuryButtonState();
}

class _LuxuryButtonState extends State<LuxuryButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled =
        widget.variant == LuxuryButtonVariant.disabled || widget.onPressed == null;
    final padding = widget.compact
        ? const EdgeInsets.symmetric(horizontal: 18, vertical: 10)
        : const EdgeInsets.symmetric(horizontal: 26, vertical: 14);

    BoxDecoration decoration;
    Color textColor;

    switch (widget.variant) {
      case LuxuryButtonVariant.primary:
        decoration = BoxDecoration(
          color: _hovered ? AppColors.royal : AppColors.navy,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: (_hovered ? AppColors.royal : AppColors.navy)
                  .withValues(alpha: 0.24),
              blurRadius: _hovered ? 22 : 16,
              offset: const Offset(0, 8),
            ),
          ],
        );
        textColor = AppColors.white;
        break;
      case LuxuryButtonVariant.gold:
        decoration = BoxDecoration(
          gradient: AppColors.gradGold,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: AppColors.gold),
          boxShadow: AppColors.shadowGold,
        );
        textColor = AppColors.navyDeep;
        break;
      case LuxuryButtonVariant.outline:
        decoration = BoxDecoration(
          color: _hovered ? AppColors.ivoryWarm : AppColors.white,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: _hovered
                ? AppColors.navy
                : AppColors.navy.withValues(alpha: 0.24),
            width: 1.5,
          ),
        );
        textColor = AppColors.navy;
        break;
      case LuxuryButtonVariant.outlineLight:
        decoration = BoxDecoration(
          color: _hovered
              ? AppColors.gold.withValues(alpha: 0.14)
              : AppColors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: _hovered
                ? AppColors.goldLight
                : AppColors.ivory.withValues(alpha: 0.35),
            width: 1.5,
          ),
        );
        textColor = _hovered ? AppColors.goldLight : AppColors.white;
        break;
      case LuxuryButtonVariant.disabled:
        decoration = BoxDecoration(
          color: const Color(0xFFEFECE4),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: const Color(0xFFE4DFD4)),
        );
        textColor = const Color(0xFFA09A8E);
        break;
    }

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      transform: Matrix4.translationValues(
        0,
        (!isDisabled && _hovered) ? -2 : 0,
        0,
      ),
      padding: padding,
      decoration: decoration,
      child: Row(
        mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.leadingIcon != null) ...[
            Icon(widget.leadingIcon, size: 17, color: textColor),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(
                size: widget.compact ? 13.5 : 14.5,
                weight: FontWeight.w600,
                color: textColor,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );

    return MouseRegion(
      cursor: isDisabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: isDisabled ? null : widget.onPressed,
        child: content,
      ),
    );
  }
}

class GoldLinkButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double fontSize;

  const GoldLinkButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.fontSize = 14,
  });

  @override
  State<GoldLinkButton> createState() => _GoldLinkButtonState();
}

class _GoldLinkButtonState extends State<GoldLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final defaultColor = widget.color ?? AppColors.goldDark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.label,
          style: AppTypography.body(
            size: widget.fontSize,
            weight: FontWeight.w600,
            color: _hovered
                ? (widget.color != null ? AppColors.white : AppColors.navy)
                : defaultColor,
          ),
        ),
      ),
    );
  }
}

class HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Gradient? gradient;
  final Color borderColor;
  final double borderRadius;
  final bool goldTopBar;
  final bool highlightBorder;
  final List<BoxShadow>? shadows;
  final bool enable3dTilt;

  const HoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(26),
    this.backgroundColor = AppColors.white,
    this.gradient,
    this.borderColor = AppColors.ivoryBorder,
    this.borderRadius = 14,
    this.goldTopBar = false,
    this.highlightBorder = false,
    this.shadows,
    this.enable3dTilt = true,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cardSurface = AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      transform: widget.enable3dTilt
          ? null
          : Matrix4.translationValues(0, _hovered ? -5 : 0, 0),
      decoration: BoxDecoration(
        color: widget.gradient == null ? widget.backgroundColor : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.highlightBorder
              ? AppColors.gold
              : (_hovered ? AppColors.goldBorder : widget.borderColor),
          width: widget.highlightBorder ? 2 : 1,
        ),
        boxShadow: widget.enable3dTilt
            ? null
            : (widget.shadows ??
                (_hovered ? AppColors.shadowMd : AppColors.shadowSm)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            Padding(padding: widget.padding, child: widget.child),
            if (widget.goldTopBar)
              Positioned(
                top: 0,
                left: 16,
                right: 16,
                child: Container(
                  height: 3,
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradGold,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final wrapped = widget.enable3dTilt
        ? TiltCard(
            borderRadius: widget.borderRadius,
            maxTilt: 0.22,
            hoverScale: 1.03,
            child: cardSurface,
          )
        : cardSurface;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: wrapped,
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final bool navy;
  final bool circular;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    this.navy = false,
    this.circular = false,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: navy
            ? AppColors.navy
            : (circular ? AppColors.white : AppColors.ivoryWarm),
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(12),
        border: Border.all(
          color: navy
              ? AppColors.gold.withValues(alpha: 0.35)
              : AppColors.goldBorder,
          width: circular ? 1.5 : 1,
        ),
        boxShadow: circular
            ? const [
                BoxShadow(
                  color: Color(0x24C9A24B),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                )
              ]
            : null,
      ),
      child: Icon(
        icon,
        size: size * 0.46,
        color: navy ? AppColors.goldLight : AppColors.goldDark,
      ),
    );
  }
}

class CheckListItem extends StatelessWidget {
  final String text;
  final bool onDark;

  const CheckListItem({
    super.key,
    required this.text,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 19,
          height: 19,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: onDark ? AppColors.goldLight : AppColors.gold,
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 12,
            color: onDark ? AppColors.goldLight : AppColors.goldDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypography.body(
              size: 14,
              color: onDark
                  ? AppColors.ivory.withValues(alpha: 0.92)
                  : AppColors.textBody,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class StatsRow extends StatelessWidget {
  final List<StatItem> stats;
  final bool onDark;

  const StatsRow({
    super.key,
    required this.stats,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.only(top: 22),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: onDark
                ? AppColors.ivory.withValues(alpha: 0.15)
                : AppColors.ivoryBorder,
          ),
        ),
      ),
      child: Wrap(
        spacing: 32,
        runSpacing: 16,
        children: stats.map((stat) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: stat.value,
                      style: AppTypography.display(
                        size: 30,
                        weight: FontWeight.w700,
                        color: onDark ? AppColors.goldLight : AppColors.navy,
                        height: 1.05,
                      ),
                    ),
                    if (stat.suffix.isNotEmpty)
                      TextSpan(
                        text: stat.suffix,
                        style: AppTypography.display(
                          size: 30,
                          weight: FontWeight.w700,
                          color:
                              onDark ? AppColors.goldLight : AppColors.goldDark,
                          height: 1.05,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                style: AppTypography.body(
                  size: 12.5,
                  color: onDark
                      ? AppColors.textOnDarkMuted
                      : AppColors.textMuted,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class TrustedBrandsStrip extends StatelessWidget {
  final List<TrustedBrand> brands;
  final String label;

  const TrustedBrandsStrip({
    super.key,
    required this.brands,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    if (brands.isEmpty) return const SizedBox.shrink();
    final isMobile = Responsive.isMobile(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.gold.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: PageContainer(
        child: isMobile
            ? Column(
                children: [
                  Text(
                    label,
                    style: AppTypography.body(
                      size: 11,
                      weight: FontWeight.w600,
                      color: AppColors.goldLight,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 10,
                    children: brands.map(_brandItem).toList(),
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: AppColors.gold.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.goldLight,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceAround,
                      spacing: 24,
                      runSpacing: 12,
                      children: brands.map(_brandItem).toList(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _brandItem(TrustedBrand brand) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          mapBackendIcon(brand.iconKey),
          size: 18,
          color: AppColors.goldLight,
        ),
        const SizedBox(width: 8),
        Text(
          brand.name,
          style: AppTypography.display(
            size: 17,
            weight: FontWeight.w600,
            color: AppColors.ivory.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }
}

class CtaBannerSection extends StatelessWidget {
  final CtaBannerData? banner;
  final void Function(CtaAction action) onAction;

  const CtaBannerSection({
    super.key,
    required this.banner,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final data = banner;
    if (data == null) return const SizedBox.shrink();
    final isMobile = Responsive.isMobile(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 52),
      child: PageContainer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: 0.38),
            ),
            boxShadow: AppColors.shadowLg,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const Positioned.fill(child: AnimatedBg(dark: true)),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 24 : 42,
                    vertical: isMobile ? 30 : 38,
                  ),
                  child: Wrap(
                    spacing: 28,
                    runSpacing: 22,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (data.eyebrow.isNotEmpty) ...[
                              EyebrowLabel(text: data.eyebrow, onDark: true),
                              const SizedBox(height: 10),
                            ],
                            RichHeadline(
                              parts: data.titleParts,
                              fontSize: isMobile ? 26 : 34,
                              onDark: true,
                            ),
                            if (data.subtitle.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                data.subtitle,
                                style: AppTypography.body(
                                  size: 15,
                                  color: AppColors.textOnDarkMuted,
                                ),
                              ),
                            ],
                            if (data.highlights.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  if (data.primaryCta != null)
                                    LuxuryButton(
                                      label: data.primaryCta!.label,
                                      variant: LuxuryButtonVariant.gold,
                                      onPressed: () =>
                                          onAction(data.primaryCta!),
                                    ),
                                  if (data.secondaryCta != null)
                                    LuxuryButton(
                                      label: data.secondaryCta!.label,
                                      variant: LuxuryButtonVariant.outlineLight,
                                      onPressed: () =>
                                          onAction(data.secondaryCta!),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (data.highlights.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 260),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: data.highlights
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child:
                                        CheckListItem(text: item, onDark: true),
                                  ),
                                )
                                .toList(),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            if (data.primaryCta != null)
                              LuxuryButton(
                                label: data.primaryCta!.label,
                                variant: LuxuryButtonVariant.gold,
                                onPressed: () => onAction(data.primaryCta!),
                              ),
                            if (data.secondaryCta != null)
                              LuxuryButton(
                                label: data.secondaryCta!.label,
                                variant: LuxuryButtonVariant.outlineLight,
                                onPressed: () => onAction(data.secondaryCta!),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.12, end: 0),
      ),
    );
  }
}

class ProcessStrip extends StatelessWidget {
  final List<ProcessStep> steps;
  final bool centeredStyle;

  const ProcessStrip({
    super.key,
    required this.steps,
    this.centeredStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : (constraints.maxWidth >= 560 ? 2 : 1);
        final itemWidth = (constraints.maxWidth - (cols - 1) * 20) / cols;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: steps.map((step) {
            return SizedBox(
              width: itemWidth,
              child: centeredStyle
                  ? Column(
                      children: [
                        _numberCircle(step.stepNumber),
                        const SizedBox(height: 10),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.display(
                            size: 16,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.servicesDescription,
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            size: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _numberCircle(step.stepNumber),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: AppTypography.display(
                                  size: 17,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                step.homeDescription,
                                style: AppTypography.body(
                                  size: 13,
                                  color: AppColors.textMuted,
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
    );
  }

  Widget _numberCircle(String number) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        number,
        style: AppTypography.display(
          size: 15,
          weight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stack) => Container(
          width: width,
          height: height,
          color: AppColors.navyMid,
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined, color: AppColors.goldLight),
        ),
      );
    }

    if (!SecurityGuard.isSafeImageUrl(url)) {
      return Container(
        width: width,
        height: height,
        color: AppColors.navyMid,
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: AppColors.goldLight),
      );
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppColors.ivoryWarm,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.gold,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stack) => Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(gradient: AppColors.gradNavy),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          color: AppColors.goldLight,
          size: 32,
        ),
      ),
    );
  }
}

class PillFilterButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const PillFilterButton({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppColors.navy : AppColors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? AppColors.navy : AppColors.ivoryBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.body(
              size: 13.5,
              weight: FontWeight.w500,
              color: active ? AppColors.white : AppColors.textBody,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
