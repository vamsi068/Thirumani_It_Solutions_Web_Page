import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/site_models.dart';
import '../security/security_guard.dart';

class SupabaseApiException implements Exception {
  final int statusCode;
  final String message;

  const SupabaseApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}
class SupabaseService {
  final http.Client _client;

  static const Set<String> _allowedReadTables = {
    'site_settings',
    'page_contents',
    'trusted_brands',
    'services',
    'process_steps',
    'portfolio_projects',
    'pricing_plans',
    'blog_posts',
    'testimonials',
    'about_missions',
    'core_values',
    'milestones',
    'team_members',
    'faqs',
    'brand_swatches',
  };

  static const Set<String> _allowedWriteTables = {
    'quote_requests',
    'contact_messages',
    'newsletter_subscribers',
  };

  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _readHeaders => const {
        'apikey': SupabaseConfig.apiKey,
        'Accept': 'application/json',
      };

  Map<String, String> get _writeHeaders => const {
        'apikey': SupabaseConfig.apiKey,
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      };

  Uri _buildPinnedUri(String table, {Map<String, String>? queryParameters}) {
    final baseUri = Uri.parse(SupabaseConfig.restBaseUrl);
    if (baseUri.scheme != 'https' || !baseUri.host.endsWith('.supabase.co')) {
      throw const SupabaseApiException(
        403,
        'Blocked request to untrusted backend host.',
      );
    }
    return Uri.parse('${SupabaseConfig.restBaseUrl}/$table')
        .replace(queryParameters: queryParameters);
  }

  Future<List<Map<String, dynamic>>> _fetchTable(
    String table, {
    String? orderBy,
  }) async {
    if (!_allowedReadTables.contains(table)) {
      throw const SupabaseApiException(403, 'Blocked unauthorized table read.');
    }

    final query = <String, String>{'select': '*'};
    if (orderBy != null && orderBy.isNotEmpty) {
      query['order'] = orderBy;
    }

    final uri = _buildPinnedUri(table, queryParameters: query);

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: _readHeaders)
          .timeout(SupabaseConfig.requestTimeout);
    } on TimeoutException {
      throw const SupabaseApiException(
        408,
        'Connection timed out while loading data. Please try again.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        response.statusCode,
        'Could not load content right now (status ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<void> _insertRow(String table, Map<String, dynamic> payload) async {
    if (!_allowedWriteTables.contains(table)) {
      throw const SupabaseApiException(403, 'Blocked unauthorized table write.');
    }

    final uri = _buildPinnedUri(table);

    final http.Response response;
    try {
      response = await _client
          .post(uri, headers: _writeHeaders, body: jsonEncode(payload))
          .timeout(SupabaseConfig.requestTimeout);
    } on TimeoutException {
      throw const SupabaseApiException(
        408,
        'Request timed out. Please check your connection and try again.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Surface safe rate-limit / duplicate feedback without leaking SQL details
      String friendly = 'Unable to submit right now. Please try again shortly.';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final code = (decoded['code'] ?? '').toString();
          final msg = (decoded['message'] ?? '').toString();
          if (code == '23505') {
            friendly = 'This email is already subscribed.';
          } else if (code == 'P0001' && msg.isNotEmpty) {
            friendly = msg;
          } else if (code == '23514') {
            friendly = 'Please check your input fields and try again.';
          }
        }
      } catch (_) {}
      throw SupabaseApiException(response.statusCode, friendly);
    }
  }

  /// Fetches all website content tables in parallel from Supabase.
  Future<SiteBundle> fetchSiteBundle() async {
    final results = await Future.wait<List<Map<String, dynamic>>>([
      _fetchTable('site_settings'),
      _fetchTable('page_contents'),
      _fetchTable('trusted_brands', orderBy: 'sort_order.asc'),
      _fetchTable('services', orderBy: 'sort_order.asc'),
      _fetchTable('process_steps', orderBy: 'sort_order.asc'),
      _fetchTable('portfolio_projects', orderBy: 'sort_order.asc'),
      _fetchTable('pricing_plans', orderBy: 'sort_order.asc'),
      _fetchTable('blog_posts', orderBy: 'sort_order.asc'),
      _fetchTable('testimonials', orderBy: 'sort_order.asc'),
      _fetchTable('about_missions', orderBy: 'sort_order.asc'),
      _fetchTable('core_values', orderBy: 'sort_order.asc'),
      _fetchTable('milestones', orderBy: 'sort_order.asc'),
      _fetchTable('team_members', orderBy: 'sort_order.asc'),
      _fetchTable('faqs', orderBy: 'sort_order.asc'),
      _fetchTable('brand_swatches', orderBy: 'sort_order.asc'),
    ]);

    if (results[0].isEmpty) {
      throw const SupabaseApiException(
        404,
        'No site settings found in Supabase. Run supabase_setup.sql first.',
      );
    }

    final settings = SiteSettings.fromJson(results[0].first);
    final pages = <String, PageContent>{};
    for (final row in results[1]) {
      final content = PageContent.fromJson(row);
      pages[content.slug] = content;
    }

    return SiteBundle(
      settings: settings,
      pages: pages,
      trustedBrands: results[2].map(TrustedBrand.fromJson).toList(),
      services: results[3]
          .map(ServiceItem.fromJson)
          .where((s) => s.slug != 'cloud-it-services')
          .toList(),
      processSteps: results[4].map(ProcessStep.fromJson).toList(),
      portfolioProjects: (() {
        final webMatched = results[5]
            .where(PortfolioProject.isSriTabemashouRow)
            .map(PortfolioProject.fromJson)
            .toList();
        final posMatched = results[5]
            .where(PortfolioProject.isSriTabemashouPosRow)
            .map(PortfolioProject.fromJson)
            .toList();
        return <PortfolioProject>[
          webMatched.isNotEmpty
              ? webMatched.first
              : PortfolioProject.sriTabemashou(),
          posMatched.isNotEmpty
              ? posMatched.first
              : PortfolioProject.sriTabemashouPos(),
        ];
      })(),
      pricingPlans: results[6].map(PricingPlan.fromJson).toList(),
      blogPosts: results[7].map(BlogPost.fromJson).toList(),
      testimonials: results[8].map(TestimonialItem.fromJson).toList(),
      aboutMissions: results[9].map(AboutMission.fromJson).toList(),
      coreValues: results[10].map(CoreValue.fromJson).toList(),
      milestones: results[11].map(MilestoneItem.fromJson).toList(),
      teamMembers: (results[12]
              .map(TeamMember.fromJson)
              .where((m) {
                final lower = m.name.toLowerCase();
                return !lower.contains('anitha desai') &&
                    !lower.contains('keerthi');
              })
              .toList()
            ..sort((a, b) => _teamMemberPriority(a)
                .compareTo(_teamMemberPriority(b)))),
      faqs: results[13]
          .map(FaqItem.fromJson)
          .where((f) => !f.question.toLowerCase().contains('estimated cost'))
          .toList(),
      brandSwatches: results[14].map(BrandSwatch.fromJson).toList(),
    );
  }

  Future<void> submitQuoteRequest({
    required String fullName,
    required String phone,
    required String email,
    required String service,
    required String projectBrief,
  }) {
    final cleanName = SecurityGuard.sanitizeText(fullName, maxLength: 120);
    final cleanPhone = SecurityGuard.sanitizeText(phone, maxLength: 25);
    final cleanEmail =
        SecurityGuard.sanitizeText(email, maxLength: 160).toLowerCase();
    final cleanService = SecurityGuard.sanitizeText(service, maxLength: 120);
    final cleanBrief =
        SecurityGuard.sanitizeText(projectBrief, maxLength: 1000);

    if (SecurityGuard.validateName(cleanName) != null ||
        SecurityGuard.validatePhone(cleanPhone) != null ||
        SecurityGuard.validateEmail(cleanEmail) != null ||
        SecurityGuard.containsSuspiciousPayload(cleanBrief)) {
      throw const SecurityValidationException(
        'Invalid or unsafe input detected. Please review your details.',
      );
    }

    return _insertRow('quote_requests', {
      'full_name': cleanName,
      'phone': cleanPhone,
      'email': cleanEmail,
      'service': cleanService,
      'project_brief': cleanBrief,
    });
  }

  Future<void> submitContactMessage({
    required String fullName,
    required String phone,
    required String email,
    required String projectType,
    required String message,
    required bool agreedTerms,
  }) {
    final cleanName = SecurityGuard.sanitizeText(fullName, maxLength: 120);
    final cleanPhone = SecurityGuard.sanitizeText(phone, maxLength: 25);
    final cleanEmail =
        SecurityGuard.sanitizeText(email, maxLength: 160).toLowerCase();
    final cleanType = SecurityGuard.sanitizeText(projectType, maxLength: 120);
    final cleanMsg = SecurityGuard.sanitizeText(message, maxLength: 500);

    if (SecurityGuard.validateName(cleanName) != null ||
        SecurityGuard.validatePhone(cleanPhone) != null ||
        SecurityGuard.validateEmail(cleanEmail) != null ||
        SecurityGuard.validateMessage(cleanMsg, requiredField: true) != null ||
        !agreedTerms) {
      throw const SecurityValidationException(
        'Invalid or unsafe input detected. Please review your message.',
      );
    }

    return _insertRow('contact_messages', {
      'full_name': cleanName,
      'phone': cleanPhone,
      'email': cleanEmail,
      'project_type': cleanType,
      'message': cleanMsg,
      'agreed_terms': agreedTerms,
    });
  }

  Future<void> submitNewsletterSubscription(String email) {
    final cleanEmail =
        SecurityGuard.sanitizeText(email, maxLength: 160).toLowerCase();
    final err = SecurityGuard.validateEmail(cleanEmail);
    if (err != null) {
      throw SecurityValidationException(err);
    }

    return _insertRow('newsletter_subscribers', {
      'email': cleanEmail,
    });
  }
}

int _teamMemberPriority(TeamMember member) {
  final name = member.name.toLowerCase();
  if (name.contains('sai prasanth')) return 1;
  if (name.contains('vamsi')) return 2;
  return 100 + member.sortOrder;
}
