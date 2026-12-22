import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/site_models.dart';

class SupabaseApiException implements Exception {
  final int statusCode;
  final String message;

  const SupabaseApiException(this.statusCode, this.message);

  @override
  String toString() => 'SupabaseApiException($statusCode): $message';
}

/// Pure REST client talking directly to Supabase PostgREST using the user's
/// publishable API key (`apikey` header) and REST base URL.
class SupabaseService {
  final http.Client _client;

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

  Future<List<Map<String, dynamic>>> _fetchTable(
    String table, {
    String? orderBy,
  }) async {
    final query = <String, String>{'select': '*'};
    if (orderBy != null && orderBy.isNotEmpty) {
      query['order'] = orderBy;
    }

    final uri = Uri.parse('${SupabaseConfig.restBaseUrl}/$table')
        .replace(queryParameters: query);

    final response = await _client.get(uri, headers: _readHeaders);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = response.body;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['message'] != null) {
          detail = decoded['message'].toString();
        }
      } catch (_) {}
      throw SupabaseApiException(
        response.statusCode,
        'Failed loading "$table": $detail',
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
    final uri = Uri.parse('${SupabaseConfig.restBaseUrl}/$table');
    final response = await _client.post(
      uri,
      headers: _writeHeaders,
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = response.body;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['message'] != null) {
          detail = decoded['message'].toString();
        }
      } catch (_) {}
      throw SupabaseApiException(
        response.statusCode,
        'Failed submitting to "$table": $detail',
      );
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
        'No row found in "site_settings". Run supabase_setup.sql in your Supabase SQL Editor.',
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
      services: results[3].map(ServiceItem.fromJson).toList(),
      processSteps: results[4].map(ProcessStep.fromJson).toList(),
      portfolioProjects: results[5].map(PortfolioProject.fromJson).toList(),
      pricingPlans: results[6].map(PricingPlan.fromJson).toList(),
      blogPosts: results[7].map(BlogPost.fromJson).toList(),
      testimonials: results[8].map(TestimonialItem.fromJson).toList(),
      aboutMissions: results[9].map(AboutMission.fromJson).toList(),
      coreValues: results[10].map(CoreValue.fromJson).toList(),
      milestones: results[11].map(MilestoneItem.fromJson).toList(),
      teamMembers: results[12].map(TeamMember.fromJson).toList(),
      faqs: results[13].map(FaqItem.fromJson).toList(),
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
    return _insertRow('quote_requests', {
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'service': service.trim(),
      'project_brief': projectBrief.trim(),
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
    return _insertRow('contact_messages', {
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'project_type': projectType.trim(),
      'message': message.trim(),
      'agreed_terms': agreedTerms,
    });
  }

  Future<void> submitNewsletterSubscription(String email) {
    return _insertRow('newsletter_subscribers', {
      'email': email.trim(),
    });
  }
}
