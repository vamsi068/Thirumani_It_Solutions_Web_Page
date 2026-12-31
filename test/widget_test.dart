import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thirumani_it_solutions_web_page/main.dart';
import 'package:thirumani_it_solutions_web_page/models/site_models.dart';
import 'package:thirumani_it_solutions_web_page/security/security_guard.dart';
import 'package:thirumani_it_solutions_web_page/services/supabase_service.dart';
import 'package:thirumani_it_solutions_web_page/state/site_controller.dart';

class _FakeSupabaseService extends SupabaseService {
  @override
  Future<SiteBundle> fetchSiteBundle() async => _sampleBundle();
}

SiteBundle _sampleBundle() {
  final settings = SiteSettings.fromJson({
    'brand_name': 'THIRUMANI',
    'brand_sub': 'IT SOLUTIONS',
    'brand_tagline': 'Technology • Trust • Transformation',
    'footer_description': 'We build websites and mobile apps.',
    'phone_display': '+91 96768 88991',
    'phone_href': 'tel:+919676888991',
    'landline': '+91 866 258 9010',
    'email_primary': 'hello@thirumaniitsolutions.com',
    'email_info': 'info@thirumaniitsolutions.com',
    'email_support': 'support@thirumaniitsolutions.com',
    'address_line1': 'Thirumani IT Solutions',
    'address_line2': 'Currency Nagar, Vijayawada, AP. 520007',
    'working_hours': 'Mon – Sat : 9:30 AM – 7:00 PM',
    'working_hours_closed': 'Sunday : Closed',
    'map_lat': 16.501621,
    'map_lng': 80.670991,
    'copyright_text': '© 2026 Thirumani IT Solutions. All rights reserved.',
    'cta_header_label': 'Get a Quote →',
    'nav_links': [
      {'label': 'Home', 'route': '/'},
      {'label': 'About', 'route': '/about'},
      {'label': 'Services', 'route': '/services'},
      {'label': 'Portfolio', 'route': '/portfolio'},
      {'label': 'Pricing', 'route': '/pricing'},
      {'label': 'Blog', 'route': '/blog'},
      {'label': 'Contact', 'route': '/contact'},
    ],
    'footer_quick_links': [
      {'label': 'Brand Identity Guide', 'route': '/brand-guide'},
    ],
    'footer_service_links': [
      {'label': 'Web Development', 'route': '/services'},
    ],
    'footer_bottom_links': [
      {'label': 'Style Guide', 'route': '/brand-guide'},
    ],
    'social_links': [
      {'label': 'LinkedIn', 'code': 'in', 'url': 'https://linkedin.com'},
    ],
    'quote_services': ['Web Development', 'Mobile App Development'],
    'contact_project_types': ['Web Development', 'Mobile App Development'],
  });

  PageContent makePage(String slug, String title) => PageContent.fromJson({
        'slug': slug,
        'page_title': title,
        'hero_eyebrow': slug.toUpperCase(),
        'hero_title_parts': [
          {'text': title, 'italic': false},
        ],
        'hero_lead': 'Lead copy for $slug',
        'hero_image_url': '',
        'hero_primary_cta': {
          'label': 'Start →',
          'action': 'quote',
          'target': 'Web Development',
        },
        'hero_secondary_cta': {
          'label': 'Portfolio',
          'action': 'route',
          'target': '/portfolio',
        },
        'hero_stats': [
          {'value': '3', 'suffix': '+', 'label': 'Projects'},
        ],
        'cta_banner': {
          'eyebrow': 'CTA',
          'title_parts': [
            {'text': 'Let us build', 'italic': false},
          ],
          'subtitle': 'Free consultation',
          'primary_cta': {
            'label': 'Talk →',
            'action': 'quote',
            'target': 'Web Development',
          },
          'highlights': ['Free Consultation'],
        },
        'extra_data': {
          'brands_label': 'TRUSTED BY BRANDS',
          'social_proof': {'avatars': [], 'rating_bold': '4.9/5'},
          'hero_cards': {
            'phone_brand': 'THIRUMANI',
            'phone_greeting': 'Good Morning',
            'left_title': 'Web Dev',
            'right_title': '98%',
          },
          'services_section': {
            'eyebrow': 'SERVICES',
            'title_parts': [
              {'text': 'Services', 'italic': false},
            ],
            'link_label': 'All →',
          },
          'about_section': {
            'eyebrow': 'ABOUT',
            'title_parts': [
              {'text': 'About', 'italic': false},
            ],
            'metrics': [
              {'value': '3', 'suffix': '+', 'label': 'Clients'},
            ],
          },
          'portfolio_section': {
            'eyebrow': 'PORTFOLIO',
            'title_parts': [
              {'text': 'Work', 'italic': false},
            ],
            'band_title_parts': [
              {'text': 'Clients', 'italic': false},
            ],
            'tabs': [
              {'key': 'all', 'label': 'All'},
            ],
          },
          'filters': [
            {'key': 'all', 'label': 'All'},
          ],
          'trust_strip': [
            {'icon': 'shield', 'label': 'Transparent Pricing'},
          ],
          'why_choose': {
            'title_parts': [
              {'text': 'Why Choose Us', 'italic': false},
            ],
            'pillars': [
              {'icon': 'sparkles', 'title': 'Quality', 'sub': 'Best'},
            ],
          },
          'hero_badges': [
            {'icon': 'shield', 'title': 'Trusted', 'sub': 'Partner'},
          ],
        },
      });

  return SiteBundle(
    settings: settings,
    pages: {
      'home': makePage('home', 'Home Page'),
      'about': makePage('about', 'About Page'),
      'services': makePage('services', 'Services Page'),
      'portfolio': makePage('portfolio', 'Portfolio Page'),
      'pricing': makePage('pricing', 'Pricing Page'),
      'blog': makePage('blog', 'Blog Page'),
      'contact': makePage('contact', 'Contact Page'),
      'brand-guide': makePage('brand-guide', 'Brand Guide Page'),
    },
    trustedBrands: const [
      TrustedBrand(id: 1, name: 'Sri Tabemashou', iconKey: 'diamond', sortOrder: 1),
    ],
    services: const [
      ServiceItem(
        id: 1,
        slug: 'web',
        title: 'Web Development',
        shortDescription: 'Fast websites',
        fullDescription: 'Full web dev',
        iconKey: 'code',
        tags: ['Flutter'],
        features: ['SEO'],
        startingPrice: '₹24,999',
        priceUnit: '/project',
        showOnHome: true,
        showOnServices: true,
        sortOrder: 1,
      ),
    ],
    processSteps: const [
      ProcessStep(
        id: 1,
        stepNumber: '01',
        title: 'Discover',
        homeDescription: 'Goals',
        servicesDescription: 'Goals',
        sortOrder: 1,
      ),
    ],
    portfolioProjects: [
      PortfolioProject.sriTabemashou(),
      PortfolioProject.sriTabemashouPos(),
    ],
    pricingPlans: const [
      PricingPlan(
        id: 1,
        packageType: 'website',
        tierName: 'STARTER',
        description: 'Small biz',
        price: '₹9,999',
        priceUnit: '/ onwards',
        submeta: 'One-time',
        valuePill: '',
        badgeText: '',
        isFeatured: false,
        bonusNote: '',
        footerNote: '',
        ctaLabel: 'Choose Starter',
        quotePreset: 'Starter Plan',
        iconKey: 'monitor',
        features: ['8 Pages'],
        sortOrder: 1,
      ),
    ],
    blogPosts: const [
      BlogPost(
        id: 1,
        title: 'Cloud Migration',
        excerpt: 'Guide',
        fullContent: 'Full content',
        author: 'Thirumani Team',
        publishedDate: '12 Mar 2025',
        readTime: '5 min read',
        categorySlug: 'cloud',
        categoryLabel: 'Cloud & IT',
        imageUrl: '',
        isFeatured: false,
        sortOrder: 1,
      ),
      BlogPost(
        id: 2,
        title: 'SEO + Performance',
        excerpt: 'Winning formula',
        fullContent: 'Full content',
        author: 'Thirumani Team',
        publishedDate: '02 Feb 2025',
        readTime: '7 min read',
        categorySlug: 'marketing',
        categoryLabel: 'Digital Marketing',
        imageUrl: '',
        isFeatured: true,
        sortOrder: 2,
      ),
    ],
    testimonials: const [
      TestimonialItem(
        id: 1,
        quote: 'Great team!',
        authorName: 'Rajesh',
        authorRole: 'Founder',
        avatarUrl: '',
        rating: 5,
        sortOrder: 1,
      ),
    ],
    aboutMissions: const [
      AboutMission(
        id: 1,
        title: 'Our Mission',
        description: 'Empower businesses',
        iconKey: 'target',
        sortOrder: 1,
      ),
    ],
    coreValues: const [
      CoreValue(
        id: 1,
        title: 'Integrity',
        description: 'Honesty',
        iconKey: 'handshake',
        sortOrder: 1,
      ),
    ],
    milestones: const [
      MilestoneItem(
        id: 1,
        year: '2026',
        title: 'The Road Ahead',
        description: 'Expanding',
        isHighlight: true,
        sortOrder: 1,
      ),
    ],
    teamMembers: const [
      TeamMember(
        id: 1,
        name: 'Thirumani Vamsi',
        role: 'Founder & CEO',
        photoUrl: '',
        linkedinUrl: '#',
        sortOrder: 1,
      ),
    ],
    faqs: const [
      FaqItem(
        id: 1,
        question: 'How long?',
        answer: 'Within 24 hours.',
        sortOrder: 1,
      ),
    ],
    brandSwatches: const [
      BrandSwatch(
        id: 1,
        name: 'Gold',
        hexCode: '#C9A24B',
        usageNote: 'Luxury Accent',
        rgbText: 'RGB 201 162 75',
        shades: ['#EED89E', '#D9B561'],
        isGradient: true,
        sortOrder: 1,
      ),
    ],
  );
}

void main() {
  testWidgets('All 7 pages open and render cleanly on Desktop without errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = SiteController(service: _FakeSupabaseService());
    await tester.pumpWidget(ThirumaniApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('THIRUMANI'), findsWidgets);

    for (final route in [
      '/',
      '/about',
      '/services',
      '/portfolio',
      '/pricing',
      '/blog',
      '/contact',
    ]) {
      controller.navigate(route);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Route $route threw an exception on desktop',
      );
    }
  });

  testWidgets('All 7 pages open and render cleanly on Mobile without errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = SiteController(service: _FakeSupabaseService());
    await tester.pumpWidget(ThirumaniApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    for (final route in [
      '/',
      '/about',
      '/services',
      '/portfolio',
      '/pricing',
      '/blog',
      '/contact',
    ]) {
      controller.navigate(route);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Route $route threw an exception on mobile',
      );
    }
  });

  testWidgets('Portfolio shows Sri Tabemashou and opens restaurant & website details on tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = SiteController(service: _FakeSupabaseService());
    await tester.pumpWidget(ThirumaniApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    controller.navigate('/portfolio');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Sri Tabemashou'), findsWidgets);
    expect(find.text('Sri Tabemashou POS'), findsWidgets);
    expect(find.text('Open Live POS ↗'), findsWidgets);
    expect(find.text('Visit Live Website ↗'), findsWidgets);
    expect(find.text('Velvet & Co.'), findsNothing);
    expect(find.text('FinEdge Dashboard'), findsNothing);

    await tester.ensureVisible(find.text('View Project Details →').first);
    await tester.tap(find.text('View Project Details →').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('About the Restaurant'), findsOneWidget);
    expect(find.text('About the Website'), findsOneWidget);
    expect(find.text('Visit Live Website ↗'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('SiteController normalizes clean and .html routes with SEO titles', () {
    expect(SiteController.normalizeRoute('/about'), '/about');
    expect(SiteController.normalizeRoute('/about.html'), '/about');
    expect(SiteController.normalizeRoute('/contact/'), '/contact');
    expect(SiteController.normalizeRoute('/unknown'), '/');
    expect(
      SiteController.routeSeoMeta['/about']?.title,
      'About - Thirumani IT Solutions',
    );
    expect(
      SiteController.routeSeoMeta['/contact']?.title,
      'Contact - Thirumani IT Solutions',
    );
    final controller = SiteController(
      service: _FakeSupabaseService(),
      initialRoute: '/about.html',
    );
    expect(controller.currentRoute, '/about');
    controller.dispose();
  });

  test('SecurityGuard blocks XSS, unsafe URLs, and rapid form spam', () {
    expect(SecurityGuard.isSafeExternalUrl('https://thirumani.com'), isTrue);
    expect(SecurityGuard.isSafeExternalUrl('tel:+919676888991'), isTrue);
    expect(SecurityGuard.isSafeExternalUrl('mailto:hello@test.com'), isTrue);
    expect(SecurityGuard.isSafeExternalUrl('javascript:alert(1)'), isFalse);
    expect(SecurityGuard.isSafeExternalUrl('data:text/html,<script>'), isFalse);

    expect(SecurityGuard.isSafeImageUrl('https://images.unsplash.com/a.jpg'), isTrue);
    expect(SecurityGuard.isSafeImageUrl('http://insecure.example/a.jpg'), isFalse);

    expect(
      SecurityGuard.validateMessage('<script>alert(1)</script>', requiredField: true),
      isNotNull,
    );
    expect(SecurityGuard.validateEmail('bad-email'), isNotNull);
    expect(SecurityGuard.validateEmail('hello@thirumani.com'), isNull);

    FormRateLimiter.resetForTest();
    final oldMount = DateTime.now().subtract(const Duration(seconds: 5));
    FormRateLimiter.checkAndRecord(formKey: 'test_form', formMountedAt: oldMount);
    expect(
      () => FormRateLimiter.checkAndRecord(
        formKey: 'test_form',
        formMountedAt: oldMount,
      ),
      throwsA(isA<SecurityValidationException>()),
    );
  });
}
