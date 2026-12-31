import 'package:flutter/foundation.dart';

import '../models/site_models.dart';
import '../services/supabase_service.dart';
import '../utils/browser_history.dart';

class RouteSeoMeta {
  final String title;
  final String description;
  final String canonicalUrl;

  const RouteSeoMeta({
    required this.title,
    required this.description,
    required this.canonicalUrl,
  });
}

/// App-wide state controller that fetches all content strictly from Supabase
/// and keeps navigation synchronized across the shared Header/Footer shell
/// and browser URL history.
class SiteController extends ChangeNotifier {
  final SupabaseService _service;

  SiteBundle? _bundle;
  bool _isLoading = true;
  String? _error;
  late String _currentRoute;
  late final void Function() _removePopStateListener;
  final Set<int> _bookmarkedPostIds = <int>{};

  static const String siteOrigin = 'https://thirumaniitsolution.info';

  static const Map<String, RouteSeoMeta> routeSeoMeta = {
    '/': RouteSeoMeta(
      title:
          'Thirumani IT Solutions | Website Design & Mobile App Development in Vijayawada',
      description:
          'Top-rated website design and mobile app development company in Vijayawada. Thirumani IT Solutions builds custom business websites, Flutter Android & iOS apps, e-commerce stores, and UI/UX design.',
      canonicalUrl: '$siteOrigin/',
    ),
    '/about': RouteSeoMeta(
      title: 'About - Thirumani IT Solutions',
      description:
          'Learn about Thirumani IT Solutions in Vijayawada — our story, leadership team, core values, and commitment to crafting custom websites, mobile apps, and cloud POS platforms.',
      canonicalUrl: '$siteOrigin/about',
    ),
    '/services': RouteSeoMeta(
      title: 'Services - Thirumani IT Solutions',
      description:
          'Explore web development, Flutter Android & iOS mobile app development, e-commerce platforms, custom cloud POS systems, and UI/UX design services by Thirumani IT Solutions.',
      canonicalUrl: '$siteOrigin/services',
    ),
    '/portfolio': RouteSeoMeta(
      title: 'Portfolio - Thirumani IT Solutions',
      description:
          'Explore live websites and software built by Thirumani IT Solutions, including the Sri Tabemashou Restaurant Website and Sri Tabemashou Cloud POS platform.',
      canonicalUrl: '$siteOrigin/portfolio',
    ),
    '/pricing': RouteSeoMeta(
      title: 'Pricing - Thirumani IT Solutions',
      description:
          'Transparent website and mobile app development packages from Thirumani IT Solutions in Vijayawada with dedicated support and zero hidden costs.',
      canonicalUrl: '$siteOrigin/pricing',
    ),
    '/blog': RouteSeoMeta(
      title: 'Blog - Thirumani IT Solutions',
      description:
          'Engineering insights, web development guides, mobile app tips, and digital growth strategies from Thirumani IT Solutions.',
      canonicalUrl: '$siteOrigin/blog',
    ),
    '/contact': RouteSeoMeta(
      title: 'Contact - Thirumani IT Solutions',
      description:
          'Contact Thirumani IT Solutions in Currency Nagar, Vijayawada. Call +91 96768 88991 or email connect@thirumaniitsolution.info for a free website or app consultation.',
      canonicalUrl: '$siteOrigin/contact',
    ),
  };

  SiteController({SupabaseService? service, String? initialRoute})
      : _service = service ?? SupabaseService() {
    _currentRoute = normalizeRoute(initialRoute ?? readBrowserRoute());
    _syncBrowser(_currentRoute, pushHistory: false);
    _removePopStateListener = listenBrowserPopState((route) {
      final normalized = normalizeRoute(route);
      if (_currentRoute == normalized) return;
      _currentRoute = normalized;
      _syncBrowser(normalized, pushHistory: false);
      notifyListeners();
    });
  }

  SiteBundle? get bundle => _bundle;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentRoute => _currentRoute;
  Set<int> get bookmarkedPostIds => _bookmarkedPostIds;

  static const Set<String> validRoutes = {
    '/',
    '/about',
    '/services',
    '/portfolio',
    '/pricing',
    '/blog',
    '/contact',
  };

  static String normalizeRoute(String route) {
    var clean = route.trim().toLowerCase();
    if (clean.endsWith('.html')) {
      clean = clean.substring(0, clean.length - 5);
    }
    if (clean.length > 1 && clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return validRoutes.contains(clean) ? clean : '/';
  }

  void _syncBrowser(String route, {required bool pushHistory}) {
    final meta = routeSeoMeta[route] ?? routeSeoMeta['/']!;
    syncBrowserRoute(
      route: route,
      title: meta.title,
      description: meta.description,
      canonicalUrl: meta.canonicalUrl,
      pushHistory: pushHistory,
    );
  }

  Future<void> loadSiteData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bundle = await _service.fetchSiteBundle();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void navigate(String route) {
    final normalized = normalizeRoute(route);
    if (_currentRoute == normalized) return;
    _currentRoute = normalized;
    _syncBrowser(normalized, pushHistory: true);
    notifyListeners();
  }

  @override
  void dispose() {
    _removePopStateListener();
    super.dispose();
  }

  bool toggleBookmark(int postId) {
    final added = _bookmarkedPostIds.add(postId);
    if (!added) {
      _bookmarkedPostIds.remove(postId);
    }
    notifyListeners();
    return added;
  }

  Future<void> submitQuote({
    required String fullName,
    required String phone,
    required String email,
    required String service,
    required String projectBrief,
  }) {
    return _service.submitQuoteRequest(
      fullName: fullName,
      phone: phone,
      email: email,
      service: service,
      projectBrief: projectBrief,
    );
  }

  Future<void> submitContact({
    required String fullName,
    required String phone,
    required String email,
    required String projectType,
    required String message,
    required bool agreedTerms,
  }) {
    return _service.submitContactMessage(
      fullName: fullName,
      phone: phone,
      email: email,
      projectType: projectType,
      message: message,
      agreedTerms: agreedTerms,
    );
  }

  Future<void> subscribeNewsletter(String email) {
    return _service.submitNewsletterSubscription(email);
  }
}
