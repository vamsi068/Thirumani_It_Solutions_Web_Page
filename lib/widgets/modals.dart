import 'package:material_ui/material_ui.dart';

import '../models/site_models.dart';
import '../security/security_guard.dart';
import '../state/site_controller.dart';
import '../theme/app_theme.dart';
import 'ui_components.dart';

Future<void> showQuoteModal(
  BuildContext context, {
  required SiteController controller,
  required SiteSettings settings,
  String? presetService,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.navyDeep.withValues(alpha: 0.72),
    builder: (dialogContext) => _QuoteModalDialog(
      controller: controller,
      settings: settings,
      presetService: presetService,
    ),
  );
}

class _QuoteModalDialog extends StatefulWidget {
  final SiteController controller;
  final SiteSettings settings;
  final String? presetService;

  const _QuoteModalDialog({
    required this.controller,
    required this.settings,
    this.presetService,
  });

  @override
  State<_QuoteModalDialog> createState() => _QuoteModalDialogState();
}

class _QuoteModalDialogState extends State<_QuoteModalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _briefCtrl = TextEditingController();
  late String _selectedService;
  late final DateTime _mountedAt;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _mountedAt = DateTime.now();
    final options = widget.settings.quoteServices;
    if (options.isNotEmpty) {
      final preset = (widget.presetService ?? '').toLowerCase();
      _selectedService = options.firstWhere(
        (opt) => preset.isNotEmpty && opt.toLowerCase().contains(preset),
        orElse: () => options.first,
      );
    } else {
      _selectedService = widget.presetService ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _briefCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      FormRateLimiter.checkAndRecord(
        formKey: 'quote_modal',
        formMountedAt: _mountedAt,
      );
      await widget.controller.submitQuote(
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        service: _selectedService,
        projectBrief: _briefCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      showLuxuryToast(
        context,
        'Thank you! Your quote request has been received. We will contact you within 24 hours.',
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
    final isMobile = Responsive.isMobile(context);

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.goldBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 22 : 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const EyebrowLabel(text: 'FREE CONSULTATION'),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.navy),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.ivory,
                        side: const BorderSide(color: AppColors.ivoryBorder),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const RichHeadline(
                  parts: [
                    TitlePart(text: 'Start Your '),
                    TitlePart(text: 'Project', italic: true),
                  ],
                  fontSize: 30,
                ),
                const SizedBox(height: 6),
                Text(
                  'Share a few details and our experts will respond with a tailored quote within 24 hours.',
                  style: AppTypography.body(
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                if (isMobile) ...[
                  _buildNameField(),
                  const SizedBox(height: 14),
                  _buildPhoneField(),
                  const SizedBox(height: 14),
                  _buildEmailField(),
                  const SizedBox(height: 14),
                  _buildServiceField(),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildNameField()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildPhoneField()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildEmailField()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildServiceField()),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Project Brief',
                  style: AppTypography.body(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _briefCtrl,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    hintText:
                        'Tell us about your goals, timeline, and features...',
                    counterText: '',
                  ),
                  validator: (v) => SecurityGuard.validateMessage(
                    v,
                    requiredField: false,
                    maxLength: 1000,
                  ),
                ),
                const SizedBox(height: 22),
                LuxuryButton(
                  label: _submitting ? 'Submitting...' : 'Request Free Quote →',
                  fullWidth: true,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Full Name *',
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(hintText: 'Your full name'),
            validator: SecurityGuard.validateName,
          ),
        ],
      );

  Widget _buildPhoneField() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phone / WhatsApp *',
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phoneCtrl,
            decoration: InputDecoration(hintText: widget.settings.phoneDisplay),
            validator: SecurityGuard.validatePhone,
          ),
        ],
      );

  Widget _buildEmailField() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Email Address *',
            style: AppTypography.body(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'you@company.com'),
            validator: SecurityGuard.validateEmail,
          ),
        ],
      );

  Widget _buildServiceField() {
    final options = widget.settings.quoteServices;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Interested Service',
          style: AppTypography.body(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: options.contains(_selectedService)
              ? _selectedService
              : (options.isNotEmpty ? options.first : null),
          isExpanded: true,
          items: options
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(size: 14, color: AppColors.navy),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedService = val);
          },
        ),
      ],
    );
  }
}

Future<void> showInfoModal(
  BuildContext context, {
  required String eyebrow,
  required String title,
  required Widget body,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.navyDeep.withValues(alpha: 0.72),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.goldBorder),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    EyebrowLabel(text: eyebrow),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.navy),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.ivory,
                        side: const BorderSide(color: AppColors.ivoryBorder),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: AppTypography.display(size: 27, weight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                body,
              ],
            ),
          ),
        ),
      );
    },
  );
}
