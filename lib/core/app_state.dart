import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/catalog.dart';
import '../models/models.dart';

class TapOnState extends ChangeNotifier {
  static const _kOnboardingKey = 'tapon_onboarding_done';
  static const _kWishlistKey = 'tapon_wishlist';
  static const _kCartKey = 'tapon_cart';
  static const _kOrdersKey = 'tapon_orders';
  static const _kAddressesKey = 'tapon_addresses';
  static const _kRecentSearchKey = 'tapon_recent_searches';
  static const _kCurrencyKey = 'tapon_currency';

  bool _initialized = false;
  bool _onboardingDone = false;
  int _currentTab = 0;
  String _selectedHomeCategory = 'All';
  String _selectedCurrencyCode = 'USD';
  String _activePromoCode = '';
  int _loyaltyPoints = 4850;
  String _memberName = 'Alex Morgan';
  String _memberEmail = 'alex.morgan@tapon.vip';
  final String _memberTier = 'TapOn Black';

  final Set<String> _wishlistIds = {'w1', 'p1', 'b1'};
  final List<CartItem> _cart = [];
  final List<OrderRecord> _orders = [];
  final List<ShippingAddress> _addresses = [];
  final List<String> _recentSearches = ['Chronograph', 'Velvet Oud', 'Crossbody'];
  final List<AppNotification> _notifications = [
    const AppNotification(
      id: 'n1',
      title: 'Private Lightning Drop Live',
      body: 'Save up to 28% on Chronographe Noir & Velvet Oud Royal for the next 6 hours.',
      category: 'Drops',
      timeLabel: '12m ago',
      productId: 'w1',
    ),
    const AppNotification(
      id: 'n2',
      title: 'Authentication Complete',
      body: 'Order #TPN-84920 passed our Geneva horology inspection and is packed for courier.',
      category: 'Orders',
      timeLabel: '2h ago',
    ),
    const AppNotification(
      id: 'n3',
      title: 'VIP Black Gift Credit Unlocked',
      body: 'Apply code VIP20 at checkout for 20% off curated orders above \$500.',
      category: 'Offers',
      timeLabel: '1d ago',
    ),
    const AppNotification(
      id: 'n4',
      title: 'Price Drop in Your Saved Vault',
      body: 'Siena Full-Grain Leather Crossbody is now \$230 below retail.',
      category: 'Offers',
      timeLabel: '2d ago',
      unread: false,
      productId: 'b1',
    ),
  ];

  // Getters
  bool get initialized => _initialized;
  bool get onboardingDone => _onboardingDone;
  int get currentTab => _currentTab;
  String get selectedHomeCategory => _selectedHomeCategory;
  String get activePromoCode => _activePromoCode;
  int get loyaltyPoints => _loyaltyPoints;
  String get memberName => _memberName;
  String get memberEmail => _memberEmail;
  String get memberTier => _memberTier;

  List<CartItem> get cart => List.unmodifiable(_cart);
  List<OrderRecord> get orders => List.unmodifiable(_orders);
  List<ShippingAddress> get addresses => List.unmodifiable(_addresses);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => n.unread).length;

  int get cartItemCount => _cart.fold<int>(0, (sum, e) => sum + e.quantity);

  int get wishlistCount => _wishlistIds.length;

  List<Product> get wishlistProducts => TapOnCatalog.products
      .where((p) => _wishlistIds.contains(p.id))
      .toList();

  CurrencyOption get currency => TapOnCatalog.currencies.firstWhere(
        (c) => c.code == _selectedCurrencyCode,
        orElse: () => TapOnCatalog.currencies.first,
      );

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  PromoCode? get appliedPromo {
    if (_activePromoCode.isEmpty) return null;
    for (final p in TapOnCatalog.promoCodes) {
      if (p.code.toUpperCase() == _activePromoCode.toUpperCase()) {
        if (selectedCartSubtotal >= p.minSpend) return p;
      }
    }
    return null;
  }

  double get selectedCartSubtotal => _cart
      .where((i) => i.selected)
      .fold<double>(0, (sum, i) => sum + i.lineTotal);

  double get selectedCartDiscount {
    final promo = appliedPromo;
    if (promo == null) return 0;
    if (promo.discountPercent > 0) {
      return selectedCartSubtotal * promo.discountPercent;
    }
    return min(promo.flatDiscount, selectedCartSubtotal);
  }

  double get freeShippingThreshold => 250.0;

  double get selectedCartShipping {
    if (selectedCartSubtotal == 0) return 0;
    if (selectedCartSubtotal >= freeShippingThreshold) return 0;
    return 18.0;
  }

  double get selectedCartTotal =>
      max(0, selectedCartSubtotal - selectedCartDiscount) + selectedCartShipping;

  bool get allCartSelected =>
      _cart.isNotEmpty && _cart.every((item) => item.selected);

  /// Formats any USD base price in the user's chosen currency.
  String formatPrice(double usdAmount, {bool decimals = false}) {
    final cur = currency;
    final converted = usdAmount * cur.rate;
    final pattern = decimals && cur.rate < 10 ? '#,##0.00' : '#,##0';
    return '${cur.symbol}${NumberFormat(pattern).format(converted)}';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool(_kOnboardingKey) ?? false;
    _selectedCurrencyCode = prefs.getString(_kCurrencyKey) ?? 'USD';

    final savedWishlist = prefs.getStringList(_kWishlistKey);
    if (savedWishlist != null) {
      _wishlistIds
        ..clear()
        ..addAll(savedWishlist);
    }

    final savedSearches = prefs.getStringList(_kRecentSearchKey);
    if (savedSearches != null) {
      _recentSearches
        ..clear()
        ..addAll(savedSearches);
    }

    final rawCart = prefs.getString(_kCartKey);
    if (rawCart != null && rawCart.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCart) as List<dynamic>;
        _cart.clear();
        for (final item in decoded) {
          final m = item as Map<String, dynamic>;
          final product = TapOnCatalog.findById(m['productId'] as String);
          if (product != null) {
            _cart.add(CartItem(
              key: m['key'] as String,
              product: product,
              quantity: (m['quantity'] as num).toInt(),
              selectedSize: m['selectedSize'] as String,
              selectedFinish: m['selectedFinish'] as String,
              unitPrice: (m['unitPrice'] as num).toDouble(),
              selected: m['selected'] as bool? ?? true,
            ));
          }
        }
      } catch (_) {}
    } else {
      // Seed 1 luxury sample item so Cart feels rich right away
      final starter = TapOnCatalog.findById('p1');
      if (starter != null) {
        _cart.add(CartItem(
          key: '${starter.id}|100 ml|Extrait 30%',
          product: starter,
          quantity: 1,
          selectedSize: '100 ml',
          selectedFinish: 'Extrait 30%',
          unitPrice: starter.price,
        ));
      }
    }

    final rawAddresses = prefs.getString(_kAddressesKey);
    if (rawAddresses != null && rawAddresses.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAddresses) as List<dynamic>;
        _addresses
          ..clear()
          ..addAll(decoded
              .map((e) => ShippingAddress.fromJson(e as Map<String, dynamic>)));
      } catch (_) {}
    }
    if (_addresses.isEmpty) {
      _addresses.addAll(const [
        ShippingAddress(
          id: 'addr1',
          label: 'Home',
          fullName: 'Alex Morgan',
          phone: '+1 415 555 0194',
          street: '420 Kensington Terrace, Apt 12B',
          city: 'New York, NY 10013',
          country: 'United States',
          isDefault: true,
        ),
        ShippingAddress(
          id: 'addr2',
          label: 'Studio',
          fullName: 'Alex Morgan',
          phone: '+1 415 555 0180',
          street: '88 Mercer Street, Suite 400',
          city: 'New York, NY 10012',
          country: 'United States',
        ),
      ]);
    }

    final rawOrders = prefs.getString(_kOrdersKey);
    if (rawOrders != null && rawOrders.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawOrders) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(
              decoded.map((e) => OrderRecord.fromJson(e as Map<String, dynamic>)));
      } catch (_) {}
    }
    if (_orders.isEmpty) {
      _orders.add(OrderRecord(
        id: 'TPN-84920',
        placedAt: DateTime.now().subtract(const Duration(days: 2)),
        items: const [
          {
            'productId': 'w2',
            'title': 'Aurelia Rose Gold Dress Watch',
            'brand': 'Valmont Genève',
            'image': 'assets/images/watch_gold.jpg',
            'variant': '39mm • Rose Gold',
            'quantity': 1,
            'unitPrice': 1980.0,
          },
        ],
        subtotal: 1980,
        discount: 198,
        shipping: 0,
        total: 1782,
        currencyCode: 'USD',
        status: 'In Transit',
        stageIndex: 3,
        addressSummary: '420 Kensington Terrace, Apt 12B, New York',
        deliveryMethod: 'VIP Insured Express',
        paymentMethod: 'Visa •••• 4829',
        giftWrapped: true,
      ));
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
  }

  void setTab(int index) {
    if (_currentTab == index) return;
    _currentTab = index;
    notifyListeners();
  }

  void setHomeCategory(String category) {
    _selectedHomeCategory = category;
    notifyListeners();
  }

  Future<void> setCurrency(String code) async {
    _selectedCurrencyCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCurrencyKey, code);
  }

  void updateProfile({required String name, required String email}) {
    _memberName = name.trim().isEmpty ? _memberName : name.trim();
    _memberEmail = email.trim().isEmpty ? _memberEmail : email.trim();
    notifyListeners();
  }

  Future<bool> toggleWishlist(String productId) async {
    final added = !_wishlistIds.contains(productId);
    if (added) {
      _wishlistIds.add(productId);
    } else {
      _wishlistIds.remove(productId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kWishlistKey, _wishlistIds.toList());
    return added;
  }

  Future<void> addToCart(
    Product product, {
    int quantity = 1,
    String? size,
    String? finish,
    double? unitPrice,
  }) async {
    final s = size ??
        (product.sizeVariants.isNotEmpty
            ? product.sizeVariants.first.label
            : 'Standard');
    final f = finish ??
        (product.finishVariants.isNotEmpty
            ? product.finishVariants.first.label
            : 'Signature');
    final price = unitPrice ?? product.price;
    final key = '${product.id}|$s|$f';
    final idx = _cart.indexWhere((i) => i.key == key);
    if (idx >= 0) {
      _cart[idx] = _cart[idx].copyWith(
        quantity: _cart[idx].quantity + quantity,
        selected: true,
      );
    } else {
      _cart.insert(
        0,
        CartItem(
          key: key,
          product: product,
          quantity: quantity,
          selectedSize: s,
          selectedFinish: f,
          unitPrice: price,
        ),
      );
    }
    notifyListeners();
    await _persistCart();
  }

  Future<void> updateCartQty(String key, int delta) async {
    final idx = _cart.indexWhere((i) => i.key == key);
    if (idx < 0) return;
    final nextQty = _cart[idx].quantity + delta;
    if (nextQty <= 0) {
      _cart.removeAt(idx);
    } else {
      _cart[idx] = _cart[idx].copyWith(quantity: nextQty);
    }
    notifyListeners();
    await _persistCart();
  }

  Future<void> toggleCartItemSelected(String key) async {
    final idx = _cart.indexWhere((i) => i.key == key);
    if (idx < 0) return;
    _cart[idx] = _cart[idx].copyWith(selected: !_cart[idx].selected);
    notifyListeners();
    await _persistCart();
  }

  Future<void> toggleSelectAllCart(bool value) async {
    for (int i = 0; i < _cart.length; i++) {
      _cart[i] = _cart[i].copyWith(selected: value);
    }
    notifyListeners();
    await _persistCart();
  }

  Future<void> removeCartItem(String key) async {
    _cart.removeWhere((i) => i.key == key);
    notifyListeners();
    await _persistCart();
  }

  String? applyPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      _activePromoCode = '';
      notifyListeners();
      return null;
    }
    PromoCode? found;
    for (final p in TapOnCatalog.promoCodes) {
      if (p.code == normalized) found = p;
    }
    if (found == null) {
      return 'Invalid code. Try TAPON10, VIP20, or GOLD50.';
    }
    if (selectedCartSubtotal < found.minSpend) {
      return 'Minimum spend ${formatPrice(found.minSpend)} required for ${found.code}.';
    }
    _activePromoCode = found.code;
    notifyListeners();
    return null;
  }

  void clearPromoCode() {
    _activePromoCode = '';
    notifyListeners();
  }

  Future<void> addAddress(ShippingAddress addr) async {
    if (addr.isDefault) {
      for (int i = 0; i < _addresses.length; i++) {
        final a = _addresses[i];
        _addresses[i] = ShippingAddress(
          id: a.id,
          label: a.label,
          fullName: a.fullName,
          phone: a.phone,
          street: a.street,
          city: a.city,
          country: a.country,
          isDefault: false,
        );
      }
    }
    _addresses.insert(0, addr);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kAddressesKey,
      jsonEncode(_addresses.map((e) => e.toJson()).toList()),
    );
  }

  Future<OrderRecord> placeOrder({
    required ShippingAddress address,
    required String deliveryMethod,
    required double deliveryFee,
    required String paymentMethod,
    required bool giftWrapped,
    List<CartItem>? directItems,
  }) async {
    final itemsToBuy = directItems ?? _cart.where((i) => i.selected).toList();
    final subtotal = itemsToBuy.fold<double>(0, (s, i) => s + i.lineTotal);
    final discount = directItems != null ? 0.0 : selectedCartDiscount;
    final total = max(0.0, subtotal - discount) + deliveryFee;

    final randomNum = 10000 + Random().nextInt(89999);
    final order = OrderRecord(
      id: 'TPN-$randomNum',
      placedAt: DateTime.now(),
      items: itemsToBuy
          .map((i) => {
                'productId': i.product.id,
                'title': i.product.title,
                'brand': i.product.brand,
                'image': i.product.primaryImage,
                'variant': '${i.selectedSize} • ${i.selectedFinish}',
                'quantity': i.quantity,
                'unitPrice': i.unitPrice,
              })
          .toList(),
      subtotal: subtotal,
      discount: discount,
      shipping: deliveryFee,
      total: total,
      currencyCode: _selectedCurrencyCode,
      status: 'Authenticated',
      stageIndex: 1,
      addressSummary: address.summary,
      deliveryMethod: deliveryMethod,
      paymentMethod: paymentMethod,
      giftWrapped: giftWrapped,
    );

    _orders.insert(0, order);
    _loyaltyPoints += (total * 0.5).round();
    _notifications.insert(
      0,
      AppNotification(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Order #${order.id} Confirmed',
        body: 'Your luxury parcel is queued for authentication & insured dispatch.',
        category: 'Orders',
        timeLabel: 'Just now',
      ),
    );

    if (directItems == null) {
      _cart.removeWhere((i) => i.selected);
      _activePromoCode = '';
      await _persistCart();
    }

    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kOrdersKey,
      jsonEncode(_orders.map((e) => e.toJson()).toList()),
    );
    return order;
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.removeWhere((e) => e.toLowerCase() == trimmed.toLowerCase());
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 8) _recentSearches.removeLast();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecentSearchKey, _recentSearches);
  }

  Future<void> removeRecentSearch(String query) async {
    _recentSearches.remove(query);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecentSearchKey, _recentSearches);
  }

  Future<void> clearRecentSearches() async {
    _recentSearches.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecentSearchKey, _recentSearches);
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(unread: false);
    }
    notifyListeners();
  }

  void dismissNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  Future<void> _persistCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kCartKey,
      jsonEncode(_cart.map((e) => e.toJson()).toList()),
    );
  }
}
