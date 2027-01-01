import 'package:flutter/material.dart';
import '../models/models.dart';

class TapOnCatalog {
  TapOnCatalog._();

  static const List<CurrencyOption> currencies = [
    CurrencyOption(code: 'LKR', symbol: 'Rs. ', rate: 300.0, label: 'Sri Lankan Rupee'),
    CurrencyOption(code: 'USD', symbol: '\$', rate: 1.0, label: 'US Dollar'),
    CurrencyOption(code: 'EUR', symbol: '€', rate: 0.92, label: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', rate: 0.79, label: 'British Pound'),
    CurrencyOption(code: 'AED', symbol: 'AED ', rate: 3.67, label: 'UAE Dirham'),
  ];

  static const List<PromoCode> promoCodes = [
    PromoCode(
      code: 'TAPON10',
      title: 'Welcome Privilege',
      description: '10% off your entire TapOn order',
      discountPercent: 0.10,
      minSpend: 100,
    ),
    PromoCode(
      code: 'VIP20',
      title: 'Black Member Drop',
      description: '20% off luxury orders above min spend',
      discountPercent: 0.20,
      minSpend: 500,
    ),
    PromoCode(
      code: 'GOLD50',
      title: 'Atelier Gift Credit',
      description: 'Instant VIP savings credit on eligible orders',
      flatDiscount: 50,
      minSpend: 300,
    ),
  ];

  static const List<String> trendingSearches = [
    'Chronograph',
    'Oud Elixir',
    'Rose Gold Watch',
    'Leather Weekender',
    'Titanium Aviator',
    'Limited Vault',
    'Parfum Extrait',
    'Signet Ring',
  ];

  static const List<CategoryInfo> categories = [
    CategoryInfo(
      name: 'Watches',
      subtitle: 'Automatic, Chrono & Dress',
      image: 'assets/images/watch_chronograph.jpg',
      icon: Icons.watch_rounded,
      itemCount: 6,
      subcategories: ['Automatic', 'Chronograph', 'Diver', 'Dress', 'Skeleton'],
    ),
    CategoryInfo(
      name: 'Perfumes',
      subtitle: 'Extrait, Oud & Floral',
      image: 'assets/images/perfume_oud.jpg',
      icon: Icons.spa_rounded,
      itemCount: 6,
      subcategories: ['Oud & Wood', 'Amber', 'Floral', 'Citrus', 'Noir Extrait'],
    ),
    CategoryInfo(
      name: 'Bags',
      subtitle: 'Full-Grain Italian Leather',
      image: 'assets/images/bag_leather.jpg',
      icon: Icons.shopping_bag_rounded,
      itemCount: 2,
      subcategories: ['Crossbody', 'Tote', 'Weekender', 'Cardholders'],
    ),
    CategoryInfo(
      name: 'Eyewear',
      subtitle: 'Polarized Titanium Frames',
      image: 'assets/images/eyewear_aviator.jpg',
      icon: Icons.wb_sunny_rounded,
      itemCount: 2,
      subcategories: ['Aviator', 'Wayfarer', 'Acetate', 'Limited'],
    ),
    CategoryInfo(
      name: 'Jewelry',
      subtitle: '18K Vermeil & Fine Stones',
      image: 'assets/images/jewelry_bracelet.jpg',
      icon: Icons.diamond_rounded,
      itemCount: 2,
      subcategories: ['Bracelets', 'Rings', 'Cuffs', 'Heirloom'],
    ),
    CategoryInfo(
      name: 'Accessories',
      subtitle: 'Wallets & Studio Footwear',
      image: 'assets/images/wallet_leather.jpg',
      icon: Icons.style_rounded,
      itemCount: 2,
      subcategories: ['Leather Goods', 'Sneakers', 'Travel Cases'],
    ),
  ];

  static const List<String> brandHouses = [
    'Valmont Genève',
    'Maison Dorée',
    'Atelier Solène',
    'Aurelio Milano',
    'Verve Paris',
    'Nordik Kron',
  ];

  static const List<EditorialSlide> editorialSlides = [
    EditorialSlide(
      eyebrow: 'AUTUMN PRIVATE DROP',
      headline: 'Curated icons,\nauthenticated.',
      ctaLabel: 'Explore the Vault',
      filterCategory: 'All',
      panelImages: [
        'assets/images/editorial_watch.jpg',
        'assets/images/editorial_perfume.jpg',
        'assets/images/editorial_fashion.jpg',
      ],
      gradientColors: [Color(0xFF1A1C24), Color(0xFF0E0F14)],
    ),
    EditorialSlide(
      eyebrow: 'SWISS HOROLOGY EDIT',
      headline: 'Precision built\nfor generations.',
      ctaLabel: 'Shop Watches',
      filterCategory: 'Watches',
      panelImages: [
        'assets/images/watch_gold.jpg',
        'assets/images/watch_skeleton.jpg',
        'assets/images/watch_diver.jpg',
      ],
      gradientColors: [Color(0xFF1F1912), Color(0xFF0F0D0A)],
    ),
    EditorialSlide(
      eyebrow: 'HAUTE PARFUMERIE',
      headline: 'Rare botanicals,\nlingering warmth.',
      ctaLabel: 'Shop Perfumes',
      filterCategory: 'Perfumes',
      panelImages: [
        'assets/images/perfume_amber.jpg',
        'assets/images/perfume_rose.jpg',
        'assets/images/perfume_noir.jpg',
      ],
      gradientColors: [Color(0xFF121F1A), Color(0xFF0B110F)],
    ),
  ];

  static const List<Product> products = [
    // ---- WATCHES (6) ----
    Product(
      id: 'w1',
      title: 'Chronographe Noir Automatic 42mm',
      brand: 'Valmont Genève',
      category: 'Watches',
      price: 2480,
      originalPrice: 3100,
      rating: 4.9,
      reviewCount: 418,
      soldCount: 1240,
      stockLeft: 4,
      images: [
        'assets/images/watch_chronograph.jpg',
        'assets/images/editorial_watch.jpg',
        'assets/images/watch_classic.jpg',
      ],
      badge: 'Lightning',
      isLightningDeal: true,
      isFeatured: true,
      shortNote: 'Sapphire crystal • 72h power reserve • Swiss caliber',
      description:
          'Engineered inside our Geneva partner atelier, the Chronographe Noir pairs a brushed 316L steel case with a sunray obsidian dial and anti-reflective domed sapphire crystal. Hand-finished baton indices catch low ambient light while the column-wheel automatic movement delivers 72 hours of uninterrupted precision.',
      sizeVariants: [
        ProductVariant(id: '40', label: '40mm', sublabel: 'Classic Fit'),
        ProductVariant(id: '42', label: '42mm', sublabel: 'Statement', priceDelta: 120),
      ],
      finishVariants: [
        ProductVariant(id: 'steel', label: 'Brushed Steel', swatchColor: Color(0xFFB5B9C0)),
        ProductVariant(id: 'onyx', label: 'Stealth Onyx', swatchColor: Color(0xFF1E2026), priceDelta: 180),
        ProductVariant(id: 'gold', label: 'Champagne Gold', swatchColor: Color(0xFFC8A050), priceDelta: 340),
      ],
      specs: {
        'Movement': 'Automatic Cal. VG-890',
        'Power Reserve': '72 Hours',
        'Case Material': '316L Surgical Steel',
        'Crystal': 'Domed Sapphire AR',
        'Water Resistance': '100m / 10 ATM',
        'Strap Width': '20mm Quick-Release',
      },
      reviews: [
        ProductReview(
          author: 'Daniel K.',
          tier: 'Black Member',
          rating: 5.0,
          date: '2 days ago',
          comment: 'The finish around the bezel rivals pieces three times the price. Arrived sealed with the authentication certificate in 24 hours.',
        ),
        ProductReview(
          author: 'Amira S.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '1 week ago',
          comment: 'Bought this as an anniversary gift. The presentation box and weighty feel instantly stood out.',
        ),
      ],
      origin: 'Geneva, Switzerland',
      warranty: '5-Year International Warranty',
    ),
    Product(
      id: 'w2',
      title: 'Aurelia Rose Gold Dress Watch',
      brand: 'Valmont Genève',
      category: 'Watches',
      price: 1890,
      originalPrice: 2450,
      rating: 4.9,
      reviewCount: 286,
      soldCount: 890,
      stockLeft: 7,
      images: [
        'assets/images/watch_gold.jpg',
        'assets/images/watch_minimal.jpg',
        'assets/images/editorial_watch.jpg',
      ],
      badge: 'Exclusive',
      isFeatured: true,
      shortNote: 'Ultra-thin 7.2mm profile • Alligator-grain strap',
      description:
          'A quiet masterclass in proportion. The Aurelia slips effortlessly beneath a tailored cuff with its sculpted 7.2mm case, warm 18K rose-gold PVD sheen, and creamy mother-of-pearl sub-seconds dial.',
      sizeVariants: [
        ProductVariant(id: '36', label: '36mm', sublabel: 'Slim Profile'),
        ProductVariant(id: '39', label: '39mm', sublabel: 'Universal', priceDelta: 90),
      ],
      finishVariants: [
        ProductVariant(id: 'rose', label: 'Rose Gold', swatchColor: Color(0xFFD09C82)),
        ProductVariant(id: 'yellow', label: 'Heritage Gold', swatchColor: Color(0xFFD4AF37)),
        ProductVariant(id: 'silver', label: 'Sterling Silver', swatchColor: Color(0xFFD4D7DC)),
      ],
      specs: {
        'Movement': 'Ultra-Thin Automatic',
        'Case Thickness': '7.2 mm',
        'Crystal': 'Scratchproof Sapphire',
        'Strap': 'Italian Calfskin Leather',
        'Water Resistance': '50m / 5 ATM',
      },
      reviews: [
        ProductReview(
          author: 'Elena R.',
          tier: 'Black Member',
          rating: 5.0,
          date: '4 days ago',
          comment: 'Subtle, refined, and catches the evening light beautifully without feeling loud.',
        ),
      ],
      origin: 'Geneva, Switzerland',
      warranty: '5-Year International Warranty',
    ),
    Product(
      id: 'w3',
      title: 'Abyssal Ceramic Diver 300M',
      brand: 'Nordik Kron',
      category: 'Watches',
      price: 1640,
      originalPrice: 2290,
      rating: 4.8,
      reviewCount: 512,
      soldCount: 1620,
      stockLeft: 3,
      images: [
        'assets/images/watch_diver.jpg',
        'assets/images/watch_chronograph.jpg',
      ],
      badge: 'Vault',
      isVaultDeal: true,
      isFeatured: true,
      shortNote: 'Ceramic bezel • Super-LumiNova • Helium valve',
      description:
          'Built for depth and styled for dinner. Featuring a crisp 120-click ceramic bezel, screw-down crown, and vivid Super-LumiNova markers housed inside a satin-brushed titanium chassis.',
      sizeVariants: [
        ProductVariant(id: '41', label: '41mm', sublabel: 'Standard'),
        ProductVariant(id: '43', label: '43mm', sublabel: 'Expedition', priceDelta: 100),
      ],
      finishVariants: [
        ProductVariant(id: 'obsidian', label: 'Deep Ocean', swatchColor: Color(0xFF1A2836)),
        ProductVariant(id: 'emerald', label: 'Forest Ceramic', swatchColor: Color(0xFF0E6245), priceDelta: 60),
      ],
      specs: {
        'Movement': 'COSC Automatic NK-4',
        'Water Resistance': '300m / 30 ATM',
        'Bezel': '120-Click Zirconia Ceramic',
        'Lume': 'BGW9 Super-LumiNova',
      },
      reviews: [
        ProductReview(
          author: 'Marcus T.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '6 days ago',
          comment: 'The bezel action is ridiculously crisp. Zero back-play and wears super balanced.',
        ),
      ],
      origin: 'Zurich, Switzerland',
      warranty: '4-Year International Warranty',
    ),
    Product(
      id: 'w4',
      title: 'Minimalist Horizon Heritage',
      brand: 'Nordik Kron',
      category: 'Watches',
      price: 790,
      originalPrice: 1050,
      rating: 4.7,
      reviewCount: 641,
      soldCount: 2480,
      stockLeft: 14,
      images: [
        'assets/images/watch_minimal.jpg',
        'assets/images/watch_gold.jpg',
      ],
      badge: 'Bestseller',
      shortNote: 'Scandinavian dial • Sapphire glass • Quick-change strap',
      description:
          'Stripped of every distraction, the Horizon celebrates crisp geometry and effortless legibility. Ideal as a refined daily companion paired with tool-free quick-release straps.',
      sizeVariants: [
        ProductVariant(id: '38', label: '38mm'),
        ProductVariant(id: '40', label: '40mm', priceDelta: 40),
      ],
      finishVariants: [
        ProductVariant(id: 'ivory', label: 'Ivory / Tan', swatchColor: Color(0xFFDDD3C0)),
        ProductVariant(id: 'charcoal', label: 'Charcoal / Black', swatchColor: Color(0xFF2B2E35)),
      ],
      specs: {
        'Movement': 'Swiss Automatic Grade',
        'Crystal': 'Flat Sapphire',
        'Strap': 'Vegetable-Tanned Leather',
        'Water Resistance': '50m',
      },
      reviews: [
        ProductReview(
          author: 'Noah P.',
          tier: 'Silver Member',
          rating: 4.7,
          date: '2 weeks ago',
          comment: 'Cleanest everyday watch I have owned. Goes with linen shirts and suits alike.',
        ),
      ],
      origin: 'Copenhagen, Denmark',
      warranty: '3-Year Warranty',
    ),
    Product(
      id: 'w5',
      title: 'Sovereign Tourbillon Skeleton',
      brand: 'Valmont Genève',
      category: 'Watches',
      price: 3890,
      originalPrice: 4950,
      rating: 5.0,
      reviewCount: 94,
      soldCount: 218,
      stockLeft: 2,
      images: [
        'assets/images/watch_skeleton.jpg',
        'assets/images/watch_chronograph.jpg',
      ],
      badge: 'Limited',
      isFeatured: true,
      shortNote: 'Open-heart movement • Individually numbered 1–250',
      description:
          'Every gear bridge is chamfered and skeletonized to reveal the mesmerizing heartbeat of mechanical horology. Each caseback is laser-engraved with its unique collector serial number.',
      sizeVariants: [
        ProductVariant(id: '41', label: '41mm', sublabel: 'Numbered Edition'),
      ],
      finishVariants: [
        ProductVariant(id: 'titanium', label: 'Brushed Titanium', swatchColor: Color(0xFF8C929C)),
        ProductVariant(id: 'rose', label: '18K Rose Vermeil', swatchColor: Color(0xFFC5937A), priceDelta: 250),
      ],
      specs: {
        'Edition': 'Limited to 250 Pieces',
        'Movement': 'Hand-Wound Openwork Cal.',
        'Jewels': '29 Synthetic Rubies',
        'Exhibition Back': 'Full Sapphire Display',
      },
      reviews: [
        ProductReview(
          author: 'Vikram D.',
          tier: 'Black Member',
          rating: 5.0,
          date: '5 days ago',
          comment: 'A true conversation starter. The depth on the skeletonized dial is unreal in person.',
        ),
      ],
      origin: 'Geneva, Switzerland',
      warranty: '7-Year Collector Warranty',
    ),
    Product(
      id: 'w6',
      title: 'Classic Regent Automatic 39mm',
      brand: 'Aurelio Milano',
      category: 'Watches',
      price: 1290,
      originalPrice: 1680,
      rating: 4.8,
      reviewCount: 325,
      soldCount: 1120,
      stockLeft: 9,
      images: [
        'assets/images/watch_classic.jpg',
        'assets/images/watch_minimal.jpg',
      ],
      badge: 'New',
      shortNote: 'Fluted bezel • Roman numerals • Italian leather',
      description:
          'Inspired by mid-century Milanese tailoring, the Classic Regent marries a delicately fluted bezel with sapphire-blue feuille hands and a silk-textured dial.',
      sizeVariants: [
        ProductVariant(id: '39', label: '39mm'),
        ProductVariant(id: '41', label: '41mm', priceDelta: 65),
      ],
      finishVariants: [
        ProductVariant(id: 'slate', label: 'Silver / Navy', swatchColor: Color(0xFF283A52)),
        ProductVariant(id: 'cream', label: 'Champagne / Brown', swatchColor: Color(0xFFD5BE93)),
      ],
      specs: {
        'Movement': 'Automatic 28,800 vph',
        'Dial': 'Sunray Guilloché',
        'Clasp': 'Butterfly Deployant',
        'Water Resistance': '50m',
      },
      reviews: [
        ProductReview(
          author: 'Sophia L.',
          tier: 'Gold Member',
          rating: 4.9,
          date: '3 weeks ago',
          comment: 'The butterfly clasp makes wearing it daily feel effortless.',
        ),
      ],
      origin: 'Milan, Italy',
      warranty: '4-Year Warranty',
    ),

    // ---- PERFUMES (6) ----
    Product(
      id: 'p1',
      title: 'Velvet Oud Royal Extrait de Parfum',
      brand: 'Maison Dorée',
      category: 'Perfumes',
      price: 265,
      originalPrice: 340,
      rating: 4.9,
      reviewCount: 842,
      soldCount: 3920,
      stockLeft: 6,
      images: [
        'assets/images/perfume_oud.jpg',
        'assets/images/editorial_perfume.jpg',
      ],
      badge: 'Lightning',
      isLightningDeal: true,
      isFeatured: true,
      shortNote: 'Smoked agarwood • Saffron • Warm amber resin',
      description:
          'Macerated for 14 weeks in Grasse, Velvet Oud Royal opens with radiant Calabrian bergamot and crimson saffron before deepening into rare smoked agarwood, Bulgarian rose, and golden labdanum.',
      sizeVariants: [
        ProductVariant(id: '50', label: '50 ml', sublabel: 'Travel Edition', priceDelta: -65),
        ProductVariant(id: '100', label: '100 ml', sublabel: 'Signature'),
        ProductVariant(id: '200', label: '200 ml', sublabel: 'Flacon', priceDelta: 175),
      ],
      finishVariants: [
        ProductVariant(id: 'extrait', label: 'Extrait 30%', swatchColor: Color(0xFF4B301E)),
        ProductVariant(id: 'reserve', label: 'Private Reserve', swatchColor: Color(0xFFC8A050), priceDelta: 45),
      ],
      specs: {
        'Concentration': '30% Extrait de Parfum',
        'Top Notes': 'Saffron, Bergamot, Pink Pepper',
        'Heart Notes': 'Turkish Rose, Incense, Leather',
        'Base Notes': 'Aged Oud, Amber, Sandalwood',
        'Longevity': '12+ Hours',
      },
      reviews: [
        ProductReview(
          author: 'Layla H.',
          tier: 'Black Member',
          rating: 5.0,
          date: '1 day ago',
          comment: 'Instant compliment magnet. Two sprays lasted from morning meetings well into late dinner.',
        ),
        ProductReview(
          author: 'Omar A.',
          tier: 'Gold Member',
          rating: 4.9,
          date: '1 week ago',
          comment: 'Deep, smooth, never harsh. Easily my signature autumn fragrance now.',
        ),
      ],
      origin: 'Grasse, France',
      warranty: 'Authenticity Seal Guaranteed',
    ),
    Product(
      id: 'p2',
      title: 'Rose de Minuit Eau de Parfum',
      brand: 'Verve Paris',
      category: 'Perfumes',
      price: 198,
      originalPrice: 255,
      rating: 4.8,
      reviewCount: 615,
      soldCount: 2840,
      stockLeft: 11,
      images: [
        'assets/images/perfume_rose.jpg',
        'assets/images/perfume_gold.jpg',
      ],
      badge: 'Bestseller',
      isFeatured: true,
      shortNote: 'Damask rose • White musk • Pink lychee',
      description:
          'A luminous floral-woody composition that balances velvet Damask rose petals with crisp pear blossom, sparkling lychee, and a soft cashmere musk dry-down.',
      sizeVariants: [
        ProductVariant(id: '50', label: '50 ml', priceDelta: -48),
        ProductVariant(id: '100', label: '100 ml'),
      ],
      finishVariants: [
        ProductVariant(id: 'edp', label: 'Signature EDP', swatchColor: Color(0xFFD89FA6)),
        ProductVariant(id: 'intense', label: 'Intense', swatchColor: Color(0xFF9E4253), priceDelta: 30),
      ],
      specs: {
        'Concentration': '22% Eau de Parfum',
        'Top Notes': 'Lychee, Pear, Mandarin',
        'Heart Notes': 'Damask Rose, Peony, Jasmine',
        'Base Notes': 'White Musk, Cedar, Cashmere',
        'Longevity': '9–11 Hours',
      },
      reviews: [
        ProductReview(
          author: 'Claire M.',
          tier: 'Gold Member',
          rating: 4.9,
          date: '5 days ago',
          comment: 'Modern, fresh, never powdery. The heavy glass bottle feels gorgeous on my vanity.',
        ),
      ],
      origin: 'Paris, France',
      warranty: 'Authenticity Seal Guaranteed',
    ),
    Product(
      id: 'p3',
      title: 'Ambre Doré Collector Flacon',
      brand: 'Maison Dorée',
      category: 'Perfumes',
      price: 159,
      originalPrice: 245,
      rating: 4.8,
      reviewCount: 403,
      soldCount: 1950,
      stockLeft: 5,
      images: [
        'assets/images/perfume_amber.jpg',
        'assets/images/perfume_oud.jpg',
      ],
      badge: 'Vault',
      isVaultDeal: true,
      shortNote: 'Roasted tonka • Vanilla bean • Warm benzoin',
      description:
          'Wrap yourself in liquid gold. Ambre Doré layers smoky Madagascar vanilla and caramelized benzoin over velvety cardamom and dry cedarwood.',
      sizeVariants: [
        ProductVariant(id: '50', label: '50 ml', priceDelta: -39),
        ProductVariant(id: '100', label: '100 ml'),
      ],
      finishVariants: [
        ProductVariant(id: 'amber', label: 'Amber Reserve', swatchColor: Color(0xFFB56E2D)),
      ],
      specs: {
        'Concentration': '25% Parfum',
        'Top Notes': 'Cardamom, Sweet Orange',
        'Heart Notes': 'Benzoin, Cinnamon Leaf',
        'Base Notes': 'Madagascar Vanilla, Tonka, Amber',
      },
      reviews: [
        ProductReview(
          author: 'Lucas B.',
          tier: 'Silver Member',
          rating: 4.8,
          date: '10 days ago',
          comment: 'Insane value in the Private Vault. Smells like a warm luxury lounge.',
        ),
      ],
      origin: 'Grasse, France',
      warranty: 'Authenticity Seal Guaranteed',
    ),
    Product(
      id: 'p4',
      title: 'Obsidian Noir Intense Parfum',
      brand: 'Verve Paris',
      category: 'Perfumes',
      price: 215,
      originalPrice: 270,
      rating: 4.9,
      reviewCount: 378,
      soldCount: 1690,
      stockLeft: 8,
      images: [
        'assets/images/perfume_noir.jpg',
        'assets/images/perfume_amber.jpg',
      ],
      badge: 'New',
      shortNote: 'Black vetiver • Smoked iris • Dark leather',
      description:
          'Tailored for midnight wear. Crisp black pepper collides with cold Florentine iris, Haitian vetiver, and supple suede.',
      sizeVariants: [
        ProductVariant(id: '50', label: '50 ml', priceDelta: -55),
        ProductVariant(id: '100', label: '100 ml'),
      ],
      finishVariants: [
        ProductVariant(id: 'noir', label: 'Noir Intense', swatchColor: Color(0xFF191B20)),
      ],
      specs: {
        'Concentration': '26% Parfum Intense',
        'Key Notes': 'Iris, Vetiver, Black Pepper, Suede',
        'Longevity': '11+ Hours',
      },
      reviews: [
        ProductReview(
          author: 'Adrian V.',
          tier: 'Black Member',
          rating: 5.0,
          date: '3 days ago',
          comment: 'Sharp, masculine, unforgettable dry-down.',
        ),
      ],
      origin: 'Paris, France',
      warranty: 'Authenticity Seal Guaranteed',
    ),
    Product(
      id: 'p5',
      title: 'Lumière d’Or Botanical Mist',
      brand: 'Atelier Solène',
      category: 'Perfumes',
      price: 175,
      originalPrice: 225,
      rating: 4.7,
      reviewCount: 229,
      soldCount: 980,
      stockLeft: 12,
      images: [
        'assets/images/perfume_gold.jpg',
        'assets/images/perfume_citrus.jpg',
      ],
      badge: 'Exclusive',
      shortNote: 'Neroli blossom • White tea • Golden honey',
      description:
          'Mediterranean morning bottled. Sparkling neroli, hand-picked white tea leaves, and delicate acacia honey leave an airy luminous trail.',
      sizeVariants: [
        ProductVariant(id: '75', label: '75 ml'),
        ProductVariant(id: '150', label: '150 ml', priceDelta: 75),
      ],
      finishVariants: [
        ProductVariant(id: 'classic', label: 'Eau Lumière', swatchColor: Color(0xFFE3C47E)),
      ],
      specs: {
        'Concentration': '18% Eau de Parfum',
        'Key Notes': 'Neroli, White Tea, Bergamot, Honey',
      },
      reviews: [
        ProductReview(
          author: 'Hannah W.',
          tier: 'Gold Member',
          rating: 4.7,
          date: '2 weeks ago',
          comment: 'Effortlessly radiant for warm afternoons.',
        ),
      ],
      origin: 'Lyon, France',
      warranty: 'Authenticity Seal Guaranteed',
    ),
    Product(
      id: 'p6',
      title: 'Citrus Bergamote Atelier 100ml',
      brand: 'Atelier Solène',
      category: 'Perfumes',
      price: 145,
      originalPrice: 195,
      rating: 4.8,
      reviewCount: 304,
      soldCount: 1540,
      stockLeft: 15,
      images: [
        'assets/images/perfume_citrus.jpg',
        'assets/images/perfume_gold.jpg',
      ],
      badge: 'Lightning',
      isLightningDeal: true,
      shortNote: 'Sicilian lemon • Green fig • Sea salt cedar',
      description:
          'Sun-drenched Sicilian citrus grounded by Mediterranean fig leaf, crisp mineral sea salt, and silky white cedarwood.',
      sizeVariants: [
        ProductVariant(id: '50', label: '50 ml', priceDelta: -35),
        ProductVariant(id: '100', label: '100 ml'),
      ],
      finishVariants: [
        ProductVariant(id: 'fresh', label: 'Pure Cologne', swatchColor: Color(0xFF91B8A5)),
      ],
      specs: {
        'Concentration': '20% Eau de Parfum',
        'Longevity': '8+ Hours',
      },
      reviews: [
        ProductReview(
          author: 'Maya C.',
          tier: 'Silver Member',
          rating: 4.8,
          date: '8 days ago',
          comment: 'Refined freshness without ever smelling synthetic.',
        ),
      ],
      origin: 'Milan, Italy',
      warranty: 'Authenticity Seal Guaranteed',
    ),

    // ---- BAGS (2) ----
    Product(
      id: 'b1',
      title: 'Siena Full-Grain Leather Crossbody',
      brand: 'Aurelio Milano',
      category: 'Bags',
      price: 690,
      originalPrice: 920,
      rating: 4.9,
      reviewCount: 274,
      soldCount: 845,
      stockLeft: 5,
      images: [
        'assets/images/bag_leather.jpg',
        'assets/images/editorial_fashion.jpg',
      ],
      badge: 'Exclusive',
      isFeatured: true,
      shortNote: 'Tuscan calfskin • Brushed brass hardware • Suede lining',
      description:
          'Hand-stitched in Tuscany from vegetable-tanned full-grain calfskin that develops a luminous patina over years of travel. Finished with custom brushed brass hardware and plush micro-suede interior pockets.',
      sizeVariants: [
        ProductVariant(id: 'mini', label: 'Compact', sublabel: '21cm', priceDelta: -90),
        ProductVariant(id: 'std', label: 'Standard', sublabel: '26cm'),
      ],
      finishVariants: [
        ProductVariant(id: 'cognac', label: 'Cognac Saddle', swatchColor: Color(0xFF8A4B2A)),
        ProductVariant(id: 'noir', label: 'Obsidian Black', swatchColor: Color(0xFF1A1B1F)),
      ],
      specs: {
        'Material': '100% Tuscan Full-Grain Leather',
        'Lining': 'Alcantara Micro-Suede',
        'Hardware': 'Brushed Antiqued Brass',
        'Strap Drop': 'Adjustable 46–56 cm',
      },
      reviews: [
        ProductReview(
          author: 'Isabella F.',
          tier: 'Black Member',
          rating: 5.0,
          date: '4 days ago',
          comment: 'The leather aroma and stitching density are pure luxury. Fits phone, cardholder, sunglasses, and perfume easily.',
        ),
      ],
      origin: 'Florence, Italy',
      warranty: '3-Year Craftsmanship Guarantee',
    ),
    Product(
      id: 'b2',
      title: 'Palazzo Structured Atelier Tote',
      brand: 'Aurelio Milano',
      category: 'Bags',
      price: 540,
      originalPrice: 780,
      rating: 4.8,
      reviewCount: 193,
      soldCount: 612,
      stockLeft: 4,
      images: [
        'assets/images/bag_tote.jpg',
        'assets/images/bag_leather.jpg',
      ],
      badge: 'Vault',
      isVaultDeal: true,
      shortNote: 'Pebbled leather • Magnetic lock • Dust bag included',
      description:
          'Architectural poise built for daily motion. The Palazzo balances generous interior organization with sleek hand-painted edges and protective brass base feet.',
      sizeVariants: [
        ProductVariant(id: 'med', label: 'Medium'),
        ProductVariant(id: 'lg', label: 'Carryall', priceDelta: 110),
      ],
      finishVariants: [
        ProductVariant(id: 'taupe', label: 'Warm Taupe', swatchColor: Color(0xFFA99B8C)),
        ProductVariant(id: 'espresso', label: 'Espresso', swatchColor: Color(0xFF3E2920)),
      ],
      specs: {
        'Material': 'Italian Pebbled Calfskin',
        'Closure': 'Concealed Magnetic Clasp',
        'Weight': '680 g',
      },
      reviews: [
        ProductReview(
          author: 'Nadia G.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '12 days ago',
          comment: 'Stands upright on its own and looks refined in boardrooms.',
        ),
      ],
      origin: 'Milan, Italy',
      warranty: '3-Year Craftsmanship Guarantee',
    ),

    // ---- EYEWEAR (2) ----
    Product(
      id: 'e1',
      title: 'Solstice Titanium Polarized Aviator',
      brand: 'Nordik Kron',
      category: 'Eyewear',
      price: 320,
      originalPrice: 410,
      rating: 4.8,
      reviewCount: 356,
      soldCount: 1410,
      stockLeft: 10,
      images: [
        'assets/images/eyewear_aviator.jpg',
        'assets/images/eyewear_classic.jpg',
      ],
      badge: 'Bestseller',
      shortNote: 'Featherlight β-titanium • UV400 polarized lens',
      description:
          'Precision-milled from Japanese beta-titanium for a weightless 16-gram fit. Polarized mineral-glass lenses cut harsh glare while elevating contrast.',
      sizeVariants: [
        ProductVariant(id: '55', label: '55mm'),
        ProductVariant(id: '58', label: '58mm'),
      ],
      finishVariants: [
        ProductVariant(id: 'gold', label: 'Gold / Green', swatchColor: Color(0xFFC8A050)),
        ProductVariant(id: 'gun', label: 'Gunmetal / Smoke', swatchColor: Color(0xFF454952)),
      ],
      specs: {
        'Frame': 'Japanese β-Titanium',
        'Lenses': 'Polarized Mineral Glass UV400',
        'Weight': '16 g',
      },
      reviews: [
        ProductReview(
          author: 'Ryan M.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '9 days ago',
          comment: 'Zero pressure on the nose bridge even after six hours driving.',
        ),
      ],
      origin: 'Sabae, Japan',
      warranty: '2-Year Optical Warranty',
    ),
    Product(
      id: 'e2',
      title: 'Riviera Acetate Heritage Frames',
      brand: 'Atelier Solène',
      category: 'Eyewear',
      price: 275,
      originalPrice: 360,
      rating: 4.7,
      reviewCount: 184,
      soldCount: 790,
      stockLeft: 7,
      images: [
        'assets/images/eyewear_classic.jpg',
        'assets/images/eyewear_aviator.jpg',
      ],
      badge: 'New',
      shortNote: 'Hand-polished acetate • 5-barrel steel hinges',
      description:
          'Sculpted on the French Riviera silhouette with warm hand-polished bio-acetate and fortified five-barrel hinges that glide shut with precision.',
      sizeVariants: [
        ProductVariant(id: '52', label: '52mm'),
      ],
      finishVariants: [
        ProductVariant(id: 'tortoise', label: 'Tortoise Amber', swatchColor: Color(0xFF7A4B25)),
        ProductVariant(id: 'jet', label: 'Jet Noir', swatchColor: Color(0xFF141518)),
      ],
      specs: {
        'Material': 'Mazzucchelli Bio-Acetate',
        'Protection': '100% UVA / UVB',
      },
      reviews: [
        ProductReview(
          author: 'Zara N.',
          tier: 'Silver Member',
          rating: 4.7,
          date: '2 weeks ago',
          comment: 'Classic proportions that flatter instantly.',
        ),
      ],
      origin: 'Paris, France',
      warranty: '2-Year Optical Warranty',
    ),

    // ---- JEWELRY (2) ----
    Product(
      id: 'j1',
      title: 'Aurum Vermeil Tennis Bracelet',
      brand: 'Maison Dorée',
      category: 'Jewelry',
      price: 420,
      originalPrice: 560,
      rating: 4.9,
      reviewCount: 238,
      soldCount: 940,
      stockLeft: 6,
      images: [
        'assets/images/jewelry_bracelet.jpg',
        'assets/images/jewelry_ring.jpg',
      ],
      badge: 'Lightning',
      isLightningDeal: true,
      shortNote: '18K gold vermeil • Hand-set brilliant stones',
      description:
          'Fluid articulation and remarkable sparkle. Thirty-eight individually prong-set brilliant stones rest in thick 18K gold vermeil over recycled sterling silver.',
      sizeVariants: [
        ProductVariant(id: '16', label: '16 cm'),
        ProductVariant(id: '18', label: '18 cm'),
      ],
      finishVariants: [
        ProductVariant(id: 'gold', label: '18K Yellow Vermeil', swatchColor: Color(0xFFD6B05C)),
        ProductVariant(id: 'white', label: 'Rhodium Silver', swatchColor: Color(0xFFD8DCE2)),
      ],
      specs: {
        'Base Metal': '925 Recycled Sterling Silver',
        'Plating': '2.5-Micron 18K Gold Vermeil',
        'Clasp': 'Double-Safety Box Lock',
      },
      reviews: [
        ProductReview(
          author: 'Priya S.',
          tier: 'Black Member',
          rating: 5.0,
          date: '6 days ago',
          comment: 'Dainty enough to stack beside my rose gold watch and catches light everywhere.',
        ),
      ],
      origin: 'Paris, France',
      warranty: 'Lifetime Shine Guarantee',
    ),
    Product(
      id: 'j2',
      title: 'Heritage 18K Signet Pendant Set',
      brand: 'Maison Dorée',
      category: 'Jewelry',
      price: 345,
      originalPrice: 440,
      rating: 4.8,
      reviewCount: 162,
      soldCount: 510,
      stockLeft: 9,
      images: [
        'assets/images/jewelry_ring.jpg',
        'assets/images/jewelry_bracelet.jpg',
      ],
      badge: 'Exclusive',
      shortNote: 'Satin brushed gold • Hypoallergenic finish',
      description:
          'Heirloom geometry updated for modern layering. Comes gift-sealed in our velvet TapOn presentation tray.',
      sizeVariants: [
        ProductVariant(id: 'std', label: 'Standard Set'),
      ],
      finishVariants: [
        ProductVariant(id: 'gold', label: 'Champagne Gold', swatchColor: Color(0xFFC8A050)),
      ],
      specs: {
        'Finish': 'Satin & Mirror Polish',
        'Hypoallergenic': 'Nickel-Free',
      },
      reviews: [
        ProductReview(
          author: 'Maya R.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '11 days ago',
          comment: 'Packaging alone felt like opening a fine boutique gift.',
        ),
      ],
      origin: 'Antwerp, Belgium',
      warranty: 'Lifetime Shine Guarantee',
    ),

    // ---- ACCESSORIES (2) ----
    Product(
      id: 'a1',
      title: 'Milano Calfskin Bifold & Card Set',
      brand: 'Aurelio Milano',
      category: 'Accessories',
      price: 185,
      originalPrice: 245,
      rating: 4.8,
      reviewCount: 421,
      soldCount: 1780,
      stockLeft: 13,
      images: [
        'assets/images/wallet_leather.jpg',
        'assets/images/editorial_fashion.jpg',
      ],
      badge: 'Bestseller',
      shortNote: 'RFID shielded • 8 card slots • Gift boxed',
      description:
          'Slim precision cut from smooth Italian calfskin with seamless folded corners, RFID-shielding lining, and burnished edges.',
      sizeVariants: [
        ProductVariant(id: 'slim', label: 'Slim Bifold'),
      ],
      finishVariants: [
        ProductVariant(id: 'espresso', label: 'Espresso', swatchColor: Color(0xFF432C22)),
        ProductVariant(id: 'black', label: 'Obsidian', swatchColor: Color(0xFF17181C)),
      ],
      specs: {
        'Material': 'Full-Grain Calfskin',
        'Capacity': '8 Cards + Full Bill Sleeve',
        'Protection': 'RFID Shielded',
      },
      reviews: [
        ProductReview(
          author: 'Kevin J.',
          tier: 'Gold Member',
          rating: 4.9,
          date: '1 week ago',
          comment: 'Zero pocket bulk and ages beautifully.',
        ),
      ],
      origin: 'Milan, Italy',
      warranty: '3-Year Warranty',
    ),
    Product(
      id: 'a2',
      title: 'Atelier Court Low Leather Sneakers',
      brand: 'Aurelio Milano',
      category: 'Accessories',
      price: 385,
      originalPrice: 520,
      rating: 4.8,
      reviewCount: 205,
      soldCount: 680,
      stockLeft: 6,
      images: [
        'assets/images/sneaker_luxury.jpg',
        'assets/images/editorial_fashion.jpg',
      ],
      badge: 'Vault',
      isVaultDeal: true,
      shortNote: 'Hand-stitched cupsole • Soft calfskin lining',
      description:
          'Architectural minimalist sneaker crafted with butter-soft leather uppers, waxed cotton laces, and a cushioned Italian stitched cupsole.',
      sizeVariants: [
        ProductVariant(id: '40', label: 'EU 40'),
        ProductVariant(id: '41', label: 'EU 41'),
        ProductVariant(id: '42', label: 'EU 42'),
        ProductVariant(id: '43', label: 'EU 43'),
      ],
      finishVariants: [
        ProductVariant(id: 'cloud', label: 'Ivory / Heritage', swatchColor: Color(0xFFE7E2D9)),
      ],
      specs: {
        'Upper': 'Nappa & Suede Calfskin',
        'Sole': 'Margom Stitched Rubber',
        'Origin': 'Marche, Italy',
      },
      reviews: [
        ProductReview(
          author: 'Liam O.',
          tier: 'Gold Member',
          rating: 4.8,
          date: '14 days ago',
          comment: 'Comfortable straight out of the box with zero break-in.',
        ),
      ],
      origin: 'Marche, Italy',
      warranty: '2-Year Craftsmanship Warranty',
    ),
  ];

  static Product? findById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
