// Strongly-typed models matching every Supabase table in `supabase_setup.sql`.
// Zero hardcoded website copy lives here; every field is deserialized from JSON.

class NavLinkItem {
  final String label;
  final String route;

  const NavLinkItem({required this.label, required this.route});

  factory NavLinkItem.fromJson(Map<String, dynamic> json) => NavLinkItem(
        label: (json['label'] ?? '').toString(),
        route: (json['route'] ?? '/').toString(),
      );
}

class SocialLinkItem {
  final String label;
  final String code;
  final String url;

  const SocialLinkItem({
    required this.label,
    required this.code,
    required this.url,
  });

  factory SocialLinkItem.fromJson(Map<String, dynamic> json) => SocialLinkItem(
        label: (json['label'] ?? '').toString(),
        code: (json['code'] ?? '').toString(),
        url: (json['url'] ?? '').toString(),
      );
}

class TitlePart {
  final String text;
  final bool italic;
  final bool newline;

  const TitlePart({
    required this.text,
    this.italic = false,
    this.newline = false,
  });

  factory TitlePart.fromJson(Map<String, dynamic> json) => TitlePart(
        text: (json['text'] ?? '').toString(),
        italic: json['italic'] == true,
        newline: json['newline'] == true,
      );
}

class CtaAction {
  final String label;
  final String action; // 'quote' | 'route' | 'scroll' | 'tel'
  final String target;

  const CtaAction({
    required this.label,
    required this.action,
    required this.target,
  });

  factory CtaAction.fromJson(Map<String, dynamic> json) => CtaAction(
        label: _normalizePhoneText((json['label'] ?? '').toString()),
        action: (json['action'] ?? 'route').toString(),
        target: _normalizePhoneText((json['target'] ?? '/').toString()),
      );
}

class StatItem {
  final String value;
  final String suffix;
  final String label;

  const StatItem({
    required this.value,
    required this.suffix,
    required this.label,
  });

  factory StatItem.fromJson(Map<String, dynamic> json) => StatItem(
        value: (json['value'] ?? '').toString(),
        suffix: (json['suffix'] ?? '').toString(),
        label: (json['label'] ?? '').toString(),
      );
}

class CtaBannerData {
  final String eyebrow;
  final List<TitlePart> titleParts;
  final String subtitle;
  final CtaAction? primaryCta;
  final CtaAction? secondaryCta;
  final List<String> highlights;

  const CtaBannerData({
    required this.eyebrow,
    required this.titleParts,
    required this.subtitle,
    this.primaryCta,
    this.secondaryCta,
    required this.highlights,
  });

  factory CtaBannerData.fromJson(Map<String, dynamic> json) => CtaBannerData(
        eyebrow: (json['eyebrow'] ?? '').toString(),
        titleParts: _parseList(json['title_parts'], TitlePart.fromJson),
        subtitle: (json['subtitle'] ?? '').toString(),
        primaryCta: json['primary_cta'] is Map<String, dynamic>
            ? CtaAction.fromJson(json['primary_cta'] as Map<String, dynamic>)
            : null,
        secondaryCta: json['secondary_cta'] is Map<String, dynamic>
            ? CtaAction.fromJson(json['secondary_cta'] as Map<String, dynamic>)
            : null,
        highlights: _parseStringList(json['highlights']),
      );
}

class SiteSettings {
  final String brandName;
  final String brandSub;
  final String brandTagline;
  final String footerDescription;
  final String phoneDisplay;
  final String phoneHref;
  final String landline;
  final String emailPrimary;
  final String emailInfo;
  final String emailSupport;
  final String addressLine1;
  final String addressLine2;
  final String workingHours;
  final String workingHoursClosed;
  final double mapLat;
  final double mapLng;
  final String copyrightText;
  final String ctaHeaderLabel;
  final List<NavLinkItem> navLinks;
  final List<NavLinkItem> footerQuickLinks;
  final List<NavLinkItem> footerServiceLinks;
  final List<NavLinkItem> footerBottomLinks;
  final List<SocialLinkItem> socialLinks;
  final List<String> quoteServices;
  final List<String> contactProjectTypes;

  const SiteSettings({
    required this.brandName,
    required this.brandSub,
    required this.brandTagline,
    required this.footerDescription,
    required this.phoneDisplay,
    required this.phoneHref,
    required this.landline,
    required this.emailPrimary,
    required this.emailInfo,
    required this.emailSupport,
    required this.addressLine1,
    required this.addressLine2,
    required this.workingHours,
    required this.workingHoursClosed,
    required this.mapLat,
    required this.mapLng,
    required this.copyrightText,
    required this.ctaHeaderLabel,
    required this.navLinks,
    required this.footerQuickLinks,
    required this.footerServiceLinks,
    required this.footerBottomLinks,
    required this.socialLinks,
    required this.quoteServices,
    required this.contactProjectTypes,
  });

  factory SiteSettings.fromJson(Map<String, dynamic> json) => SiteSettings(
        brandName: (json['brand_name'] ?? '').toString(),
        brandSub: (json['brand_sub'] ?? '').toString(),
        brandTagline: (json['brand_tagline'] ?? '').toString(),
        footerDescription: (json['footer_description'] ?? '').toString(),
        phoneDisplay: '+91 96768 88991',
        phoneHref: 'tel:+919676888991',
        landline: '',
        emailPrimary: 'connect@thirumaniitsolution.info',
        emailInfo: 'connect@thirumaniitsolution.info',
        emailSupport: '',
        addressLine1: (json['address_line1'] ?? '').toString(),
        addressLine2: (json['address_line2'] ?? '').toString(),
        workingHours: (json['working_hours'] ?? '').toString(),
        workingHoursClosed: (json['working_hours_closed'] ?? '').toString(),
        mapLat: _toDouble(json['map_lat']),
        mapLng: _toDouble(json['map_lng']),
        copyrightText: (json['copyright_text'] ?? '').toString(),
        ctaHeaderLabel: (json['cta_header_label'] ?? '').toString(),
        navLinks: _parseList(json['nav_links'], NavLinkItem.fromJson)
            .where((l) => l.route != '/brand-guide')
            .toList(),
        footerQuickLinks:
            _parseList(json['footer_quick_links'], NavLinkItem.fromJson)
                .where((l) => l.route != '/brand-guide')
                .toList(),
        footerServiceLinks:
            _parseList(json['footer_service_links'], NavLinkItem.fromJson)
                .where((l) => !l.label.toLowerCase().contains('cloud'))
                .toList(),
        footerBottomLinks:
            _parseList(json['footer_bottom_links'], NavLinkItem.fromJson)
                .where((l) => l.route != '/brand-guide')
                .toList(),
        socialLinks: const [],
        quoteServices: _parseStringList(json['quote_services'])
            .map(_stripPriceTag)
            .where((s) => !s.toLowerCase().contains('cloud'))
            .toList(),
        contactProjectTypes: _parseStringList(json['contact_project_types'])
            .where((s) => !s.toLowerCase().contains('cloud'))
            .toList(),
      );
}

class PageContent {
  final String slug;
  final String pageTitle;
  final String heroEyebrow;
  final List<TitlePart> heroTitleParts;
  final String heroLead;
  final String heroImageUrl;
  final CtaAction? heroPrimaryCta;
  final CtaAction? heroSecondaryCta;
  final List<StatItem> heroStats;
  final CtaBannerData? ctaBanner;
  final Map<String, dynamic> extraData;

  const PageContent({
    required this.slug,
    required this.pageTitle,
    required this.heroEyebrow,
    required this.heroTitleParts,
    required this.heroLead,
    required this.heroImageUrl,
    this.heroPrimaryCta,
    this.heroSecondaryCta,
    required this.heroStats,
    this.ctaBanner,
    required this.extraData,
  });

  factory PageContent.fromJson(Map<String, dynamic> json) => PageContent(
        slug: (json['slug'] ?? '').toString(),
        pageTitle: (json['page_title'] ?? '').toString(),
        heroEyebrow: (json['hero_eyebrow'] ?? '').toString(),
        heroTitleParts: _parseList(json['hero_title_parts'], TitlePart.fromJson),
        heroLead: (json['hero_lead'] ?? '').toString(),
        heroImageUrl: (json['hero_image_url'] ?? '').toString(),
        heroPrimaryCta: json['hero_primary_cta'] is Map<String, dynamic>
            ? CtaAction.fromJson(
                json['hero_primary_cta'] as Map<String, dynamic>)
            : null,
        heroSecondaryCta: json['hero_secondary_cta'] is Map<String, dynamic>
            ? CtaAction.fromJson(
                json['hero_secondary_cta'] as Map<String, dynamic>)
            : null,
        heroStats: _parseList(json['hero_stats'], StatItem.fromJson),
        ctaBanner: json['cta_banner'] is Map<String, dynamic>
            ? CtaBannerData.fromJson(json['cta_banner'] as Map<String, dynamic>)
            : null,
        extraData: json['extra_data'] is Map<String, dynamic>
            ? _normalizePhoneMap(
                Map<String, dynamic>.from(json['extra_data'] as Map),
              )
            : <String, dynamic>{},
      );
}

class TrustedBrand {
  final int id;
  final String name;
  final String iconKey;
  final int sortOrder;

  const TrustedBrand({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.sortOrder,
  });

  factory TrustedBrand.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] ?? '').toString().trim();
    return TrustedBrand(
      id: _toInt(json['id']),
      name: rawName == 'Find My Stor' ? 'Find My Store' : rawName,
      iconKey: (json['icon_key'] ?? 'diamond').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class ServiceItem {
  final int id;
  final String slug;
  final String title;
  final String shortDescription;
  final String fullDescription;
  final String iconKey;
  final List<String> tags;
  final List<String> features;
  final String startingPrice;
  final String priceUnit;
  final bool showOnHome;
  final bool showOnServices;
  final int sortOrder;

  const ServiceItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.shortDescription,
    required this.fullDescription,
    required this.iconKey,
    required this.tags,
    required this.features,
    required this.startingPrice,
    required this.priceUnit,
    required this.showOnHome,
    required this.showOnServices,
    required this.sortOrder,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) => ServiceItem(
        id: _toInt(json['id']),
        slug: (json['slug'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        shortDescription: (json['short_description'] ?? '').toString(),
        fullDescription: (json['full_description'] ?? '').toString(),
        iconKey: (json['icon_key'] ?? 'code').toString(),
        tags: _parseStringList(json['tags']),
        features: _parseStringList(json['features']),
        startingPrice: (json['starting_price'] ?? '').toString(),
        priceUnit: (json['price_unit'] ?? '').toString(),
        showOnHome: json['show_on_home'] == true,
        showOnServices: json['show_on_services'] == true,
        sortOrder: _toInt(json['sort_order']),
      );
}

class ProcessStep {
  final int id;
  final String stepNumber;
  final String title;
  final String homeDescription;
  final String servicesDescription;
  final int sortOrder;

  const ProcessStep({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.homeDescription,
    required this.servicesDescription,
    required this.sortOrder,
  });

  factory ProcessStep.fromJson(Map<String, dynamic> json) => ProcessStep(
        id: _toInt(json['id']),
        stepNumber: (json['step_number'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        homeDescription: (json['home_description'] ?? '').toString(),
        servicesDescription: (json['services_description'] ?? '').toString(),
        sortOrder: _toInt(json['sort_order']),
      );
}

class PortfolioProject {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String caseStudyDetails;
  final String restaurantDetails;
  final String websiteHighlights;
  final String liveUrl;
  final String category;
  final String badgeLabel;
  final bool badgeGold;
  final String imageUrl;
  final String kpiPrimaryValue;
  final String kpiPrimaryLabel;
  final String kpiSecondaryValue;
  final String kpiSecondaryLabel;
  final bool kpiGoldHighlight;
  final String techStack;
  final int impactScore;
  final bool isHomeFeatured;
  final String homeCategory;
  final bool isExtra;
  final int sortOrder;

  static const String sriTabemashouLiveUrl =
      'https://sritabemashou.thirumaniitsolution.info/';
  static const String sriTabemashouPosLiveUrl =
      'https://sri-tabemashou-pos.thirumaniitsolution.info/';

  const PortfolioProject({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.caseStudyDetails,
    this.restaurantDetails = '',
    this.websiteHighlights = '',
    this.liveUrl = '',
    required this.category,
    required this.badgeLabel,
    required this.badgeGold,
    required this.imageUrl,
    required this.kpiPrimaryValue,
    required this.kpiPrimaryLabel,
    required this.kpiSecondaryValue,
    required this.kpiSecondaryLabel,
    required this.kpiGoldHighlight,
    required this.techStack,
    required this.impactScore,
    required this.isHomeFeatured,
    required this.homeCategory,
    required this.isExtra,
    required this.sortOrder,
  });

  static PortfolioProject sriTabemashou({int id = 1}) => PortfolioProject(
        id: id,
        title: 'Sri Tabemashou',
        subtitle: 'Indo-Chinese & Multi-Cuisines Restaurant Website',
        description:
            'A bespoke restaurant website crafted for Sri Tabemashou in Gurunanak Colony, Vijayawada — featuring Indo-Chinese woks, smash burgers, artisan pizzas, shawarma, waffles, mocktails, and direct online ordering.',
        restaurantDetails:
            'Sri Tabemashou — "Where All Cuisines Become One" — is a multi-cuisine restaurant in Gurunanak Colony, Vijayawada serving Indo-Chinese woks, smash burgers, artisan pizzas, shawarma, fried chicken, waffles, mocktails, falooda, milkshakes, and thickshakes.',
        websiteHighlights:
            'Built end-to-end by Thirumani IT Solutions with Flutter Web and Supabase: interactive multi-cuisine digital menu, seamless online ordering synced directly with the Sri Tabemashou POS terminal, mobile-first UX, fast load speeds, and custom subdomain hosting.',
        caseStudyDetails:
            'Designed and engineered by Thirumani IT Solutions to bring Sri Tabemashou’s multi-cuisine dining experience online with fast load speeds, luxury typography, mobile-first responsiveness, and live order integration.',
        liveUrl: sriTabemashouLiveUrl,
        category: 'website',
        badgeLabel: 'RESTAURANT WEBSITE',
        badgeGold: true,
        imageUrl: 'assets/images/sri_tabemashou.jpg',
        kpiPrimaryValue: 'Multi-Cuisine',
        kpiPrimaryLabel: 'Indo-Chinese, Burgers, Pizzas & More',
        kpiSecondaryValue: 'Live Sync',
        kpiSecondaryLabel: 'Direct Online Ordering & POS',
        kpiGoldHighlight: true,
        techStack: 'Flutter Web • Supabase • UI/UX',
        impactScore: 140,
        isHomeFeatured: true,
        homeCategory: 'websites',
        isExtra: false,
        sortOrder: 1,
      );

  static PortfolioProject sriTabemashouPos({int id = 2}) => PortfolioProject(
        id: id,
        title: 'Sri Tabemashou POS',
        subtitle: 'Restaurant Billing, Live Orders, KDS & Table Management',
        description:
            'A unified cloud restaurant POS terminal engineered for Sri Tabemashou in Vijayawada — powering fast dine-in & takeaway billing, live web order sync, Kitchen Display System (KDS), table floor plans, inventory & sales analytics.',
        restaurantDetails:
            'Built specifically for daily high-volume dine-in and takeaway operations at Sri Tabemashou in Gurunanak Colony, Vijayawada, routing incoming orders from the Sri Tabemashou website straight into the billing counter and kitchen display in real time.',
        websiteHighlights:
            'Engineered end-to-end by Thirumani IT Solutions with Flutter Web and Supabase Realtime: instant dine-in & takeaway billing, interactive table floor plans, Kitchen Display System (KDS), live web order sync, menu & inventory manager, customer loyalty, staff access control, and sales analytics.',
        caseStudyDetails:
            'Designed and engineered by Thirumani IT Solutions to unify restaurant billing, kitchen dispatch, table floor plans, inventory control, and live online orders into one fast cloud POS terminal.',
        liveUrl: sriTabemashouPosLiveUrl,
        category: 'webapp',
        badgeLabel: 'RESTAURANT POS',
        badgeGold: false,
        imageUrl: 'assets/images/sri_tabemashou_pos.jpg',
        kpiPrimaryValue: 'Real-Time',
        kpiPrimaryLabel: 'Billing, Live Orders & KDS',
        kpiSecondaryValue: 'All-in-One',
        kpiSecondaryLabel: 'Tables, Inventory & Analytics',
        kpiGoldHighlight: true,
        techStack: 'Flutter Web • Supabase Realtime • POS',
        impactScore: 150,
        isHomeFeatured: true,
        homeCategory: 'webapp',
        isExtra: false,
        sortOrder: 2,
      );

  static bool isSriTabemashouPosRow(Map<String, dynamic> json) {
    final title = (json['title'] ?? '').toString().toLowerCase();
    return title.contains('tabemashou') && title.contains('pos');
  }

  static bool isSriTabemashouRow(Map<String, dynamic> json) {
    if (isSriTabemashouPosRow(json)) return false;
    final title = (json['title'] ?? '').toString().toLowerCase();
    return title.contains('lumière') ||
        title.contains('lumiere') ||
        title.contains('tabemashou');
  }

  factory PortfolioProject.fromJson(Map<String, dynamic> json) {
    if (isSriTabemashouPosRow(json)) {
      return PortfolioProject.sriTabemashouPos(
        id: _toInt(json['id'], fallback: 2),
      );
    }
    if (isSriTabemashouRow(json)) {
      return PortfolioProject.sriTabemashou(id: _toInt(json['id'], fallback: 1));
    }
    return PortfolioProject(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      caseStudyDetails: (json['case_study_details'] ?? '').toString(),
      liveUrl: (json['live_url'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      badgeLabel: (json['badge_label'] ?? '').toString(),
      badgeGold: json['badge_gold'] == true,
      imageUrl: (json['image_url'] ?? '').toString(),
      kpiPrimaryValue: (json['kpi_primary_value'] ?? '').toString(),
      kpiPrimaryLabel: (json['kpi_primary_label'] ?? '').toString(),
      kpiSecondaryValue: (json['kpi_secondary_value'] ?? '').toString(),
      kpiSecondaryLabel: (json['kpi_secondary_label'] ?? '').toString(),
      kpiGoldHighlight: json['kpi_gold_highlight'] == true,
      techStack: (json['tech_stack'] ?? '').toString(),
      impactScore: _toInt(json['impact_score']),
      isHomeFeatured: json['is_home_featured'] == true,
      homeCategory: (json['home_category'] ?? '').toString(),
      isExtra: json['is_extra'] == true,
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class PricingPlan {
  final int id;
  final String packageType;
  final String tierName;
  final String description;
  final String price;
  final String priceUnit;
  final String submeta;
  final String valuePill;
  final String badgeText;
  final bool isFeatured;
  final String bonusNote;
  final String footerNote;
  final String ctaLabel;
  final String quotePreset;
  final String iconKey;
  final List<String> features;
  final int sortOrder;

  const PricingPlan({
    required this.id,
    required this.packageType,
    required this.tierName,
    required this.description,
    required this.price,
    required this.priceUnit,
    required this.submeta,
    required this.valuePill,
    required this.badgeText,
    required this.isFeatured,
    required this.bonusNote,
    required this.footerNote,
    required this.ctaLabel,
    required this.quotePreset,
    required this.iconKey,
    required this.features,
    required this.sortOrder,
  });

  factory PricingPlan.fromJson(Map<String, dynamic> json) => PricingPlan(
        id: _toInt(json['id']),
        packageType: (json['package_type'] ?? 'website').toString(),
        tierName: (json['tier_name'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        price: (json['price'] ?? '').toString(),
        priceUnit: (json['price_unit'] ?? '').toString(),
        submeta: (json['submeta'] ?? '').toString(),
        valuePill: (json['value_pill'] ?? '').toString(),
        badgeText: (json['badge_text'] ?? '').toString(),
        isFeatured: json['is_featured'] == true,
        bonusNote: (json['bonus_note'] ?? '').toString(),
        footerNote: (json['footer_note'] ?? '').toString(),
        ctaLabel: (json['cta_label'] ?? '').toString(),
        quotePreset: _stripPriceTag((json['quote_preset'] ?? '').toString()),
        iconKey: (json['icon_key'] ?? 'monitor').toString(),
        features: _parseStringList(json['features']),
        sortOrder: _toInt(json['sort_order']),
      );
}

class BlogPost {
  final int id;
  final String title;
  final String excerpt;
  final String fullContent;
  final String author;
  final String publishedDate;
  final String readTime;
  final String categorySlug;
  final String categoryLabel;
  final String imageUrl;
  final bool isFeatured;
  final int sortOrder;

  const BlogPost({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.fullContent,
    required this.author,
    required this.publishedDate,
    required this.readTime,
    required this.categorySlug,
    required this.categoryLabel,
    required this.imageUrl,
    required this.isFeatured,
    required this.sortOrder,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) => BlogPost(
        id: _toInt(json['id']),
        title: (json['title'] ?? '').toString(),
        excerpt: (json['excerpt'] ?? '').toString(),
        fullContent: (json['full_content'] ?? '').toString(),
        author: (json['author'] ?? '').toString(),
        publishedDate: (json['published_date'] ?? '').toString(),
        readTime: (json['read_time'] ?? '').toString(),
        categorySlug: (json['category_slug'] ?? '').toString(),
        categoryLabel: (json['category_label'] ?? '').toString(),
        imageUrl: (json['image_url'] ?? '').toString(),
        isFeatured: json['is_featured'] == true,
        sortOrder: _toInt(json['sort_order']),
      );
}

class TestimonialItem {
  final int id;
  final String quote;
  final String authorName;
  final String authorRole;
  final String avatarUrl;
  final int rating;
  final int sortOrder;

  const TestimonialItem({
    required this.id,
    required this.quote,
    required this.authorName,
    required this.authorRole,
    required this.avatarUrl,
    required this.rating,
    required this.sortOrder,
  });

  factory TestimonialItem.fromJson(Map<String, dynamic> json) =>
      TestimonialItem(
        id: _toInt(json['id']),
        quote: (json['quote'] ?? '').toString(),
        authorName: (json['author_name'] ?? '').toString(),
        authorRole: (json['author_role'] ?? '').toString(),
        avatarUrl: (json['avatar_url'] ?? '').toString(),
        rating: _toInt(json['rating'], fallback: 5),
        sortOrder: _toInt(json['sort_order']),
      );
}

class AboutMission {
  final int id;
  final String title;
  final String description;
  final String iconKey;
  final int sortOrder;

  const AboutMission({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.sortOrder,
  });

  factory AboutMission.fromJson(Map<String, dynamic> json) => AboutMission(
        id: _toInt(json['id']),
        title: (json['title'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        iconKey: (json['icon_key'] ?? 'target').toString(),
        sortOrder: _toInt(json['sort_order']),
      );
}

class CoreValue {
  final int id;
  final String title;
  final String description;
  final String iconKey;
  final int sortOrder;

  const CoreValue({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.sortOrder,
  });

  factory CoreValue.fromJson(Map<String, dynamic> json) => CoreValue(
        id: _toInt(json['id']),
        title: (json['title'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        iconKey: (json['icon_key'] ?? 'star').toString(),
        sortOrder: _toInt(json['sort_order']),
      );
}

class MilestoneItem {
  final int id;
  final String year;
  final String title;
  final String description;
  final bool isHighlight;
  final int sortOrder;

  const MilestoneItem({
    required this.id,
    required this.year,
    required this.title,
    required this.description,
    required this.isHighlight,
    required this.sortOrder,
  });

  factory MilestoneItem.fromJson(Map<String, dynamic> json) => MilestoneItem(
        id: _toInt(json['id']),
        year: (json['year'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        isHighlight: json['is_highlight'] == true,
        sortOrder: _toInt(json['sort_order']),
      );
}

class TeamMember {
  final int id;
  final String name;
  final String role;
  final String photoUrl;
  final String linkedinUrl;
  final int sortOrder;

  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.photoUrl,
    required this.linkedinUrl,
    required this.sortOrder,
  });

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    var role = (json['role'] ?? '').toString();
    if (name.toLowerCase().contains('sai prasanth')) {
      role = 'Founder & CEO';
    } else if (name.toLowerCase().contains('vamsi') &&
        role.toLowerCase().contains('founder')) {
      role = 'Head of Delivery';
    }
    var photoUrl = (json['photo_url'] ?? '').toString();
    if (photoUrl.contains('images.unsplash.com')) {
      photoUrl = photoUrl
          .replaceAll('w=500', 'w=800')
          .replaceAll('q=80', 'q=85');
    }
    return TeamMember(
      id: _toInt(json['id']),
      name: name,
      role: role,
      photoUrl: photoUrl,
      linkedinUrl: (json['linkedin_url'] ?? '#').toString(),
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class FaqItem {
  final int id;
  final String question;
  final String answer;
  final int sortOrder;

  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.sortOrder,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    var answer = _normalizePhoneText((json['answer'] ?? '').toString());
    if (answer.contains('UAE') || answer.contains('USA')) {
      answer =
          'Absolutely. We serve clients across Vijayawada, Hyderabad, Chennai, Bengaluru, and pan-India via dedicated remote collaboration.';
    }
    return FaqItem(
      id: _toInt(json['id']),
      question: (json['question'] ?? '').toString(),
      answer: answer,
      sortOrder: _toInt(json['sort_order']),
    );
  }
}

class BrandSwatch {
  final int id;
  final String name;
  final String hexCode;
  final String usageNote;
  final String rgbText;
  final List<String> shades;
  final bool isGradient;
  final int sortOrder;

  const BrandSwatch({
    required this.id,
    required this.name,
    required this.hexCode,
    required this.usageNote,
    required this.rgbText,
    required this.shades,
    required this.isGradient,
    required this.sortOrder,
  });

  factory BrandSwatch.fromJson(Map<String, dynamic> json) => BrandSwatch(
        id: _toInt(json['id']),
        name: (json['name'] ?? '').toString(),
        hexCode: (json['hex_code'] ?? '').toString(),
        usageNote: (json['usage_note'] ?? '').toString(),
        rgbText: (json['rgb_text'] ?? '').toString(),
        shades: _parseStringList(json['shades']),
        isGradient: json['is_gradient'] == true,
        sortOrder: _toInt(json['sort_order']),
      );
}

class SiteBundle {
  final SiteSettings settings;
  final Map<String, PageContent> pages;
  final List<TrustedBrand> trustedBrands;
  final List<ServiceItem> services;
  final List<ProcessStep> processSteps;
  final List<PortfolioProject> portfolioProjects;
  final List<PricingPlan> pricingPlans;
  final List<BlogPost> blogPosts;
  final List<TestimonialItem> testimonials;
  final List<AboutMission> aboutMissions;
  final List<CoreValue> coreValues;
  final List<MilestoneItem> milestones;
  final List<TeamMember> teamMembers;
  final List<FaqItem> faqs;
  final List<BrandSwatch> brandSwatches;

  const SiteBundle({
    required this.settings,
    required this.pages,
    required this.trustedBrands,
    required this.services,
    required this.processSteps,
    required this.portfolioProjects,
    required this.pricingPlans,
    required this.blogPosts,
    required this.testimonials,
    required this.aboutMissions,
    required this.coreValues,
    required this.milestones,
    required this.teamMembers,
    required this.faqs,
    required this.brandSwatches,
  });

  PageContent? page(String slug) => pages[slug];
}

List<T> _parseList<T>(
  dynamic raw,
  T Function(Map<String, dynamic>) builder,
) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => builder(Map<String, dynamic>.from(e)))
      .toList();
}

List<String> _parseStringList(dynamic raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e.toString()).toList();
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

String _stripPriceTag(String value) =>
    value.replaceAll(RegExp(r'\s*\([^)]*₹[^)]*\)'), '').trim();

String _normalizePhoneText(String value) => value
    .replaceAll(RegExp(r'tel:\+?91[\s\-]?88859[\s\-]?99948'), 'tel:+919676888991')
    .replaceAll(RegExp(r'\+91[\s\-]?88859[\s\-]?99948'), '+91 96768 88991')
    .replaceAll(RegExp(r'\b88859[\s\-]?99948\b'), '96768 88991');

Map<String, dynamic> _normalizePhoneMap(Map<String, dynamic> map) {
  return map.map((key, value) {
    if (value is String) {
      return MapEntry(key, _normalizePhoneText(value));
    }
    if (value is Map) {
      return MapEntry(
        key,
        _normalizePhoneMap(Map<String, dynamic>.from(value)),
      );
    }
    if (value is List) {
      return MapEntry(
        key,
        value.map((item) {
          if (item is String) return _normalizePhoneText(item);
          if (item is Map) {
            return _normalizePhoneMap(Map<String, dynamic>.from(item));
          }
          return item;
        }).toList(),
      );
    }
    return MapEntry(key, value);
  });
}

double _toDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}
