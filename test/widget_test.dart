import 'package:flutter_test/flutter_test.dart';
import 'package:thirumani_it_solutions_web_page/models/site_models.dart';

void main() {
  test('SiteSettings deserializes Supabase JSON cleanly', () {
    final settings = SiteSettings.fromJson({
      'brand_name': 'THIRUMANI',
      'brand_sub': 'IT SOLUTIONS',
      'brand_tagline': 'Technology • Trust • Transformation',
      'footer_description': 'Test description',
      'phone_display': '+91 8885999948',
      'phone_href': 'tel:+918885999948',
      'landline': '+91 866 258 9010',
      'email_primary': 'hello@thirumaniitsolutions.com',
      'email_info': 'info@thirumaniitsolutions.com',
      'email_support': 'support@thirumaniitsolutions.com',
      'address_line1': 'Thirumani IT Solutions',
      'address_line2': 'Vijayawada, AP',
      'working_hours': 'Mon-Sat',
      'working_hours_closed': 'Sun Closed',
      'map_lat': 16.501621,
      'map_lng': 80.670991,
      'copyright_text': '© 2026 Thirumani',
      'cta_header_label': 'Get a Quote →',
      'nav_links': [
        {'label': 'Home', 'route': '/'},
      ],
      'footer_quick_links': [],
      'footer_service_links': [],
      'footer_bottom_links': [],
      'social_links': [],
      'quote_services': ['Web Development'],
      'contact_project_types': ['Web Development'],
    });

    expect(settings.brandName, 'THIRUMANI');
    expect(settings.navLinks.length, 1);
    expect(settings.navLinks.first.route, '/');
  });
}
