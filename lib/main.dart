import 'package:material_ui/material_ui.dart';

import 'config/supabase_config.dart';
import 'models/site_models.dart';
import 'pages/about_page.dart';
import 'pages/blog_page.dart';
import 'pages/brand_guide_page.dart';
import 'pages/contact_page.dart';
import 'pages/home_page.dart';
import 'pages/portfolio_page.dart';
import 'pages/pricing_page.dart';
import 'pages/services_page.dart';
import 'state/site_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_logo.dart';
import 'widgets/modals.dart';
import 'widgets/site_shell.dart';
import 'widgets/ui_components.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ThirumaniApp());
}

class ThirumaniApp extends StatefulWidget {
  final SiteController? controller;

  const ThirumaniApp({super.key, this.controller});

  @override
  State<ThirumaniApp> createState() => _ThirumaniAppState();
}

class _ThirumaniAppState extends State<ThirumaniApp> {
  late final SiteController _controller;
  late final bool _ownsController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SiteController();
    _controller.loadSiteData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _navigate(String route) {
    _controller.navigate(route);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleCtaAction(BuildContext context, SiteBundle bundle, CtaAction cta) {
    switch (cta.action) {
      case 'quote':
        showQuoteModal(
          context,
          controller: _controller,
          settings: bundle.settings,
          presetService: cta.target,
        );
        break;
      case 'tel':
        launchExternalUri(cta.target);
        break;
      case 'scroll':
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            520,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
          );
        }
        break;
      case 'route':
      default:
        _navigate(cta.target);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Thirumani IT Solutions',
      theme: AppTheme.build(),
      home: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isLoading && _controller.bundle == null) {
            return const _LoadingScreen();
          }

          final bundle = _controller.bundle;
          if (bundle == null) {
            return _BackendErrorScreen(
              error: _controller.error ?? 'Unable to load Supabase backend.',
              onRetry: _controller.loadSiteData,
            );
          }

          return SiteShell(
            controller: _controller,
            bundle: bundle,
            scrollController: _scrollController,
            body: _buildCurrentPage(context, bundle),
          );
        },
      ),
    );
  }

  Widget _buildCurrentPage(BuildContext context, SiteBundle bundle) {
    void openQuote(String? preset) => showQuoteModal(
          context,
          controller: _controller,
          settings: bundle.settings,
          presetService: preset,
        );

    void onCta(CtaAction cta) => _handleCtaAction(context, bundle, cta);

    switch (_controller.currentRoute) {
      case '/about':
        return AboutPage(
          bundle: bundle,
          onCtaAction: onCta,
          onNavigate: _navigate,
        );
      case '/services':
        return ServicesPage(
          bundle: bundle,
          onCtaAction: onCta,
          onOpenQuote: openQuote,
        );
      case '/portfolio':
        return PortfolioPage(
          bundle: bundle,
          onCtaAction: onCta,
          onNavigate: _navigate,
        );
      case '/pricing':
        return PricingPage(
          bundle: bundle,
          onCtaAction: onCta,
          onOpenQuote: openQuote,
        );
      case '/blog':
        return BlogPage(
          controller: _controller,
          bundle: bundle,
          onCtaAction: onCta,
          onNavigate: _navigate,
        );
      case '/contact':
        return ContactPage(
          controller: _controller,
          bundle: bundle,
          onCtaAction: onCta,
          onOpenQuote: openQuote,
        );
      case '/brand-guide':
        return BrandGuidePage(
          bundle: bundle,
          onNavigate: _navigate,
        );
      case '/':
      default:
        return HomePage(
          bundle: bundle,
          onCtaAction: onCta,
          onNavigate: _navigate,
          onOpenQuote: openQuote,
        );
    }
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ThirumaniMark(size: 56),
            const SizedBox(height: 20),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.goldDark,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading content from Supabase...',
              style: AppTypography.body(size: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackendErrorScreen extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _BackendErrorScreen({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: HoverCard(
              goldTopBar: true,
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      ThirumaniMark(size: 40),
                      SizedBox(width: 12),
                      EyebrowLabel(text: 'SUPABASE BACKEND REQUIRED'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Waiting for Supabase Tables',
                    style: AppTypography.display(size: 28),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'All website content is loaded dynamically from Supabase (no hardcoded fallback). Run supabase_setup.sql once in your Supabase SQL Editor, then click Retry.',
                    style: AppTypography.body(size: 14.5),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.ivoryWarm,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.ivoryBorder),
                    ),
                    child: SelectableText(
                      'Endpoint: ${SupabaseConfig.restBaseUrl}\nError: $error',
                      style: AppTypography.body(
                        size: 12.5,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  LuxuryButton(
                    label: 'Retry Connection →',
                    onPressed: onRetry,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
