import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../security/security_guard.dart';
import '../state/site_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_bg.dart';
import '../widgets/google_map_embed.dart';
import '../widgets/ui_components.dart';

class ContactPage extends StatefulWidget {
  final SiteController controller;
  final SiteBundle bundle;
  final void Function(CtaAction action) onCtaAction;
  final void Function(String? presetService) onOpenQuote;

  const ContactPage({
    super.key,
    required this.controller,
    required this.bundle,
    required this.onCtaAction,
    required this.onOpenQuote,
  });

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  late String _projectType;
  late final DateTime _mountedAt;
  bool _agreed = true;
  bool _submitting = false;
  int _openFaqIndex = 0;

  @override
  void initState() {
    super.initState();
    _mountedAt = DateTime.now();
    final types = widget.bundle.settings.contactProjectTypes;
    _projectType = types.isNotEmpty ? types.first : 'Web Development';
    _messageCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitContactForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      showLuxuryToast(
        context,
        'Please agree to the privacy policy and terms of service.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      FormRateLimiter.checkAndRecord(
        formKey: 'contact_form',
        formMountedAt: _mountedAt,
      );
      await widget.controller.submitContact(
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        projectType: _projectType,
        message: _messageCtrl.text,
        agreedTerms: _agreed,
      );
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _emailCtrl.clear();
      _messageCtrl.clear();
      if (!mounted) return;
      showLuxuryToast(
        context,
        'Message sent successfully! Our Vijayawada team will reply within 24 hours.',
      );
    } catch (e) {
      if (!mounted) return;
      showLuxuryToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.bundle.page('contact');
    if (page == null) return const SizedBox.shrink();

    final settings = widget.bundle.settings;
    final extra = page.extraData;
    final heroBadges = _listOfMaps(extra['hero_badges']);
    final ratingCard = _map(extra['rating_card']);
    final homeExtra = widget.bundle.page('home')?.extraData ?? const {};
    final brandsLabel =
        (homeExtra['brands_label'] ?? 'TRUSTED BY INNOVATIVE BRANDS')
            .toString();

    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Contact Hero with ambient 3D light orbs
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
                              child: _heroCopy(page, heroBadges, isMobile)
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .slideY(begin: 0.14, end: 0),
                            ),
                            const SizedBox(width: 44),
                            Expanded(
                              flex: 9,
                              child: _heroVisual(page, extra, ratingCard)
                                  .animate(delay: 180.ms)
                                  .fadeIn(duration: 650.ms)
                                  .scale(
                                    begin: const Offset(0.95, 0.95),
                                    end: const Offset(1, 1),
                                  ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _heroCopy(page, heroBadges, isMobile),
                            const SizedBox(height: 36),
                            _heroVisual(page, extra, ratingCard),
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

        // 3. Contact Form + Contact Information
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 13,
                        child: _contactFormCard(extra, settings, isMobile),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        flex: 9,
                        child: _contactInfoColumn(extra, settings),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _contactFormCard(extra, settings, isMobile),
                      const SizedBox(height: 36),
                      _contactInfoColumn(extra, settings),
                    ],
                  ),
          ),
        ),

        // 4. Interactive Map + FAQ Accordion
        Container(
          color: AppColors.ivoryWarm,
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: PageContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: _mapSection(settings)),
                      const SizedBox(width: 32),
                      Expanded(flex: 10, child: _faqSection(extra)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _mapSection(settings),
                      const SizedBox(height: 32),
                      _faqSection(extra),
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
    List<Map<String, dynamic>> badges,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EyebrowPill(text: page.heroEyebrow),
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
          spacing: 18,
          runSpacing: 14,
          children: badges.map((b) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconBadge(
                  icon: mapBackendIcon((b['icon'] ?? '').toString()),
                  size: 38,
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (b['title'] ?? '').toString(),
                      style: AppTypography.body(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: AppColors.navy,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      (b['sub'] ?? '').toString(),
                      style: AppTypography.body(
                        size: 11.5,
                        color: AppColors.textMuted,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _heroVisual(
    PageContent page,
    Map<String, dynamic> extra,
    Map<String, dynamic> ratingCard,
  ) {
    return SizedBox(
      height: 330,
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
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.goldBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: AppColors.goldLight,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (extra['response_pill'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: -8,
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
                  const IconBadge(icon: Icons.groups_outlined, size: 38),
                  const SizedBox(height: 6),
                  Text(
                    (ratingCard['title'] ?? '').toString(),
                    style: AppTypography.body(
                      size: 15,
                      weight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    '★★★★★',
                    style: AppTypography.body(
                      size: 12.5,
                      color: AppColors.gold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    (ratingCard['sub'] ?? '').toString(),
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

  Widget _contactFormCard(
    Map<String, dynamic> extra,
    SiteSettings settings,
    bool isMobile,
  ) {
    final projectTypes = settings.contactProjectTypes;

    return HoverCard(
      enable3dTilt: false,
      padding: EdgeInsets.all(isMobile ? 22 : 34),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (extra['form_title'] ?? '').toString(),
              style: AppTypography.display(size: 28, weight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              (extra['form_subtitle'] ?? '').toString(),
              style: AppTypography.body(size: 14, color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            if (isMobile) ...[
              _labeledField('Full Name *', _nameCtrl, 'Enter your full name'),
              const SizedBox(height: 16),
              _labeledField('Phone Number *', _phoneCtrl, settings.phoneDisplay),
              const SizedBox(height: 16),
              _labeledField(
                'Email Address *',
                _emailCtrl,
                'you@company.com',
                isEmail: true,
              ),
              const SizedBox(height: 16),
              _projectTypeDropdown(projectTypes),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _labeledField(
                      'Full Name *',
                      _nameCtrl,
                      'Enter your full name',
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _labeledField(
                      'Phone Number *',
                      _phoneCtrl,
                      settings.phoneDisplay,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _labeledField(
                      'Email Address *',
                      _emailCtrl,
                      'you@company.com',
                      isEmail: true,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(child: _projectTypeDropdown(projectTypes)),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Tell Us About Your Project *',
              style: AppTypography.body(
                size: 13.5,
                weight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              controller: _messageCtrl,
              maxLength: 500,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText:
                    'Share a few details about your project, goals, timeline...',
                counterText: '',
              ),
              validator: (v) =>
                  SecurityGuard.validateMessage(v, requiredField: true),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${_messageCtrl.text.length} / 500',
                  style: AppTypography.body(
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _agreed,
                  activeColor: AppColors.goldDark,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                ),
                Expanded(
                  child: Text(
                    'I agree to the privacy policy and terms of service.',
                    style: AppTypography.body(size: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LuxuryButton(
              label: _submitting ? 'Sending...' : 'Send Message  ➤',
              fullWidth: true,
              borderRadius: 10,
              onPressed: _submitting ? null : _submitContactForm,
            ),
            const SizedBox(height: 14),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (extra['form_privacy'] ?? '').toString(),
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
    );
  }

  Widget _labeledField(
    String label,
    TextEditingController ctrl,
    String hint, {
    bool isEmail = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.body(
            size: 13.5,
            weight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: ctrl,
          keyboardType:
              isEmail ? TextInputType.emailAddress : TextInputType.text,
          decoration: InputDecoration(hintText: hint),
          validator: (v) {
            if (isEmail) return SecurityGuard.validateEmail(v);
            if (label.toLowerCase().contains('phone')) {
              return SecurityGuard.validatePhone(v);
            }
            return SecurityGuard.validateName(v);
          },
        ),
      ],
    );
  }

  Widget _projectTypeDropdown(List<String> projectTypes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project Type *',
          style: AppTypography.body(
            size: 13.5,
            weight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          initialValue: projectTypes.contains(_projectType)
              ? _projectType
              : (projectTypes.isNotEmpty ? projectTypes.first : null),
          isExpanded: true,
          items: projectTypes
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(
                    t,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 14, color: AppColors.navy),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _projectType = v);
          },
        ),
      ],
    );
  }

  Widget _contactInfoColumn(
    Map<String, dynamic> extra,
    SiteSettings settings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (extra['info_title'] ?? '').toString(),
          style: AppTypography.display(size: 27, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          (extra['info_subtitle'] ?? '').toString(),
          style: AppTypography.body(size: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 24),
        _infoTile(
          Icons.location_on_outlined,
          'Visit Our Office',
          '${settings.addressLine1},\n${settings.addressLine2}',
        ),
        const SizedBox(height: 18),
        _infoTile(
          Icons.phone_outlined,
          'Call Us',
          settings.landline.isNotEmpty
              ? '${settings.phoneDisplay}\n${settings.landline}'
              : settings.phoneDisplay,
          boldFirstLine: true,
          onTap: () => launchExternalUri(settings.phoneHref),
        ),
        const SizedBox(height: 18),
        _infoTile(
          Icons.mail_outline_rounded,
          'Email Us',
          settings.emailSupport.isNotEmpty &&
                  settings.emailSupport != settings.emailPrimary
              ? '${settings.emailPrimary}\n${settings.emailSupport}'
              : settings.emailPrimary,
          boldFirstLine: true,
          onTap: () => launchExternalUri('mailto:${settings.emailPrimary}'),
        ),
        const SizedBox(height: 18),
        _infoTile(
          Icons.schedule_rounded,
          'Working Hours',
          '${settings.workingHours}\n${settings.workingHoursClosed}',
          boldFirstLine: true,
        ),
        const SizedBox(height: 26),
        HoverCard(
          gradient: AppColors.gradNavy,
          borderColor: AppColors.gold.withValues(alpha: 0.45),
          padding: const EdgeInsets.all(26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (settings.socialLinks.isNotEmpty) ...[
                Text(
                  (extra['follow_title'] ?? '').toString(),
                  style: AppTypography.display(size: 22, color: AppColors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  (extra['follow_subtitle'] ?? '').toString(),
                  style: AppTypography.body(
                    size: 13.5,
                    color: AppColors.textOnDarkMuted,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: settings.socialLinks.map((s) {
                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => launchExternalUri(s.url),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.45),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            s.code,
                            style: AppTypography.body(
                              size: 12.5,
                              weight: FontWeight.w700,
                              color: AppColors.goldLight,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              Container(
                padding: EdgeInsets.only(
                  top: settings.socialLinks.isNotEmpty ? 14 : 0,
                ),
                decoration: settings.socialLinks.isNotEmpty
                    ? BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.14),
                          ),
                        ),
                      )
                    : null,
                child: GoldLinkButton(
                  label: (extra['urgent_cta'] ?? '').toString(),
                  color: AppColors.goldLight,
                  onTap: () => widget.onOpenQuote('Urgent Support'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String value, {
    bool boldFirstLine = false,
    VoidCallback? onTap,
  }) {
    final lines = value.split('\n');
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.goldLight),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.body(
                  size: 14.5,
                  weight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 3),
              for (int i = 0; i < lines.length; i++)
                Text(
                  lines[i],
                  style: AppTypography.body(
                    size: 13.5,
                    weight: (boldFirstLine && i == 0)
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: (boldFirstLine && i == 0)
                        ? AppColors.navy
                        : AppColors.textBody,
                    height: 1.45,
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    if (onTap == null) return content;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: content),
    );
  }

  Widget _mapSection(SiteSettings settings) {
    final lat = settings.mapLat;
    final lng = settings.mapLng;

    return Container(
      height: 430,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ivoryBorder),
        boxShadow: AppColors.shadowSm,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: GoogleMapEmbed(
                lat: lat,
                lng: lng,
                title: '${settings.addressLine1} - ${settings.addressLine2}',
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  LuxuryButton(
                    label: 'Open in Google Maps',
                    variant: LuxuryButtonVariant.outline,
                    compact: true,
                    borderRadius: 10,
                    onPressed: () => launchExternalUri(
                      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.ivoryBorder),
                      boxShadow: AppColors.shadowMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.addressLine1,
                          style: AppTypography.body(
                            size: 14,
                            weight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        Text(
                          settings.addressLine2,
                          style: AppTypography.body(
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GoldLinkButton(
                          label: 'Get Directions →',
                          fontSize: 12.5,
                          onTap: () => launchExternalUri(
                            'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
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
      ),
    );
  }

  Widget _faqSection(Map<String, dynamic> extra) {
    final faqs = widget.bundle.faqs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (extra['faq_title'] ?? '').toString(),
          style: AppTypography.display(size: 28, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          (extra['faq_subtitle'] ?? '').toString(),
          style: AppTypography.body(size: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        ...faqs.asMap().entries.map((entry) {
          final idx = entry.key;
          final faq = entry.value;
          final isOpen = _openFaqIndex == idx;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: isOpen ? const Color(0xFFFCF9F2) : AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isOpen ? AppColors.goldBorder : AppColors.ivoryBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        _openFaqIndex = isOpen ? -1 : idx;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              faq.question,
                              style: AppTypography.body(
                                size: 14.5,
                                weight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.goldBorder),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              isOpen ? '−' : '+',
                              style: AppTypography.body(
                                size: 16,
                                weight: FontWeight.w600,
                                color: AppColors.goldDark,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                      child: Text(
                        faq.answer,
                        style: AppTypography.body(size: 13.5),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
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
