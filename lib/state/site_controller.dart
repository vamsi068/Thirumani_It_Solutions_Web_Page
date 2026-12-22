import 'package:flutter/foundation.dart';

import '../models/site_models.dart';
import '../services/supabase_service.dart';

/// App-wide state controller that fetches all content strictly from Supabase
/// and keeps navigation synchronized across the shared Header/Footer shell.
class SiteController extends ChangeNotifier {
  final SupabaseService _service;

  SiteBundle? _bundle;
  bool _isLoading = true;
  String? _error;
  String _currentRoute = '/';
  final Set<int> _bookmarkedPostIds = <int>{};

  SiteController({SupabaseService? service})
      : _service = service ?? SupabaseService();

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
    '/brand-guide',
  };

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
    final normalized = validRoutes.contains(route) ? route : '/';
    if (_currentRoute == normalized) return;
    _currentRoute = normalized;
    notifyListeners();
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
