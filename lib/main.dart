import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/semantics.dart' show SemanticsBinding;
import 'package:material_ui/material_ui.dart';
import 'models/site_models.dart';
import 'pages/about_page.dart';
import 'pages/blog_page.dart';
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
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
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
      _scrollController.jumpTo(0);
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
            const ThirumaniMark(size: 72),
            const SizedBox(height: 18),
            Text(
              'THIRUMANI',
              style: AppTypography.display(
                size: 30,
                weight: FontWeight.w700,
                color: AppColors.navy,
                letterSpacing: 2.2,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 18, height: 1, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  'IT SOLUTIONS',
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w600,
                    color: AppColors.goldDark,
                    letterSpacing: 3.4,
                    height: 1.0,
                  ),
                ),
                const SizedBox(width: 8),
                Container(width: 18, height: 1, color: AppColors.gold),
              ],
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
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: HoverCard(
              enable3dTilt: false,
              goldTopBar: true,
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(
                    brandName: 'THIRUMANI',
                    brandSub: 'IT SOLUTIONS',
                    markSize: 44,
                    nameFontSize: 22,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Temporarily Unavailable',
                    textAlign: TextAlign.center,
                    style: AppTypography.display(size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please check your internet connection and try again.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  LuxuryButton(
                    label: 'Try Again →',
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
