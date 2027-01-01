import 'package:flutter/material.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final double rate;
  final String label;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.rate,
    required this.label,
  });
}

class ProductVariant {
  final String id;
  final String label;
  final String? sublabel;
  final double priceDelta;
  final Color? swatchColor;

  const ProductVariant({
    required this.id,
    required this.label,
    this.sublabel,
    this.priceDelta = 0,
    this.swatchColor,
  });
}

class ProductReview {
  final String author;
  final String tier;
  final double rating;
  final String date;
  final String comment;
  final bool verified;

  const ProductReview({
    required this.author,
    required this.tier,
    required this.rating,
    required this.date,
    required this.comment,
    this.verified = true,
  });
}

class Product {
  final String id;
  final String title;
  final String brand;
  final String category; // Watches, Perfumes, Bags, Eyewear, Jewelry, Accessories
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewCount;
  final int soldCount;
  final int stockLeft;
  final List<String> images;
  final String badge; // Lightning, Vault, New, Exclusive, Bestseller, Limited
  final bool isLightningDeal;
  final bool isVaultDeal;
  final bool isFeatured;
  final String shortNote;
  final String description;
  final List<ProductVariant> sizeVariants;
  final List<ProductVariant> finishVariants;
  final Map<String, String> specs;
  final List<ProductReview> reviews;
  final String origin;
  final String warranty;

  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.soldCount,
    required this.stockLeft,
    required this.images,
    required this.badge,
    this.isLightningDeal = false,
    this.isVaultDeal = false,
    this.isFeatured = false,
    required this.shortNote,
    required this.description,
    required this.sizeVariants,
    required this.finishVariants,
    required this.specs,
    required this.reviews,
    required this.origin,
    required this.warranty,
  });

  int get discountPercent {
    if (originalPrice <= price) return 0;
    return (((originalPrice - price) / originalPrice) * 100).round();
  }

  String get primaryImage => images.first;
}

class CartItem {
  final String key;
  final Product product;
  final int quantity;
  final String selectedSize;
  final String selectedFinish;
  final double unitPrice;
  final bool selected;

  const CartItem({
    required this.key,
    required this.product,
    required this.quantity,
    required this.selectedSize,
    required this.selectedFinish,
    required this.unitPrice,
    this.selected = true,
  });

  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({
    int? quantity,
    bool? selected,
  }) {
    return CartItem(
      key: key,
      product: product,
      quantity: quantity ?? this.quantity,
      selectedSize: selectedSize,
      selectedFinish: selectedFinish,
      unitPrice: unitPrice,
      selected: selected ?? this.selected,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'productId': product.id,
        'quantity': quantity,
        'selectedSize': selectedSize,
        'selectedFinish': selectedFinish,
        'unitPrice': unitPrice,
        'selected': selected,
      };
}

class ShippingAddress {
  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String country;
  final bool isDefault;

  const ShippingAddress({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.country,
    this.isDefault = false,
  });

  String get summary => '$street, $city, $country';

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fullName': fullName,
        'phone': phone,
        'street': street,
        'city': city,
        'country': country,
        'isDefault': isDefault,
      };

  factory ShippingAddress.fromJson(Map<String, dynamic> json) =>
      ShippingAddress(
        id: json['id'] as String,
        label: json['label'] as String,
        fullName: json['fullName'] as String,
        phone: json['phone'] as String,
        street: json['street'] as String,
        city: json['city'] as String,
        country: json['country'] as String,
        isDefault: json['isDefault'] as bool? ?? false,
      );
}

class OrderRecord {
  final String id;
  final DateTime placedAt;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final String currencyCode;
  final String status; // Confirmed, Authenticated, Packed, In Transit, Delivered
  final int stageIndex; // 0..4
  final String addressSummary;
  final String deliveryMethod;
  final String paymentMethod;
  final bool giftWrapped;

  const OrderRecord({
    required this.id,
    required this.placedAt,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.currencyCode,
    required this.status,
    required this.stageIndex,
    required this.addressSummary,
    required this.deliveryMethod,
    required this.paymentMethod,
    this.giftWrapped = false,
  });

  int get totalUnits => items.fold<int>(
        0,
        (acc, e) => acc + ((e['quantity'] as num?)?.toInt() ?? 1),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'placedAt': placedAt.toIso8601String(),
        'items': items,
        'subtotal': subtotal,
        'discount': discount,
        'shipping': shipping,
        'total': total,
        'currencyCode': currencyCode,
        'status': status,
        'stageIndex': stageIndex,
        'addressSummary': addressSummary,
        'deliveryMethod': deliveryMethod,
        'paymentMethod': paymentMethod,
        'giftWrapped': giftWrapped,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) => OrderRecord(
        id: json['id'] as String,
        placedAt: DateTime.parse(json['placedAt'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        subtotal: (json['subtotal'] as num).toDouble(),
        discount: (json['discount'] as num).toDouble(),
        shipping: (json['shipping'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        currencyCode: json['currencyCode'] as String? ?? 'USD',
        status: json['status'] as String,
        stageIndex: (json['stageIndex'] as num).toInt(),
        addressSummary: json['addressSummary'] as String,
        deliveryMethod: json['deliveryMethod'] as String,
        paymentMethod: json['paymentMethod'] as String,
        giftWrapped: json['giftWrapped'] as bool? ?? false,
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String category; // Orders, Drops, Offers
  final String timeLabel;
  final bool unread;
  final String? productId;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timeLabel,
    this.unread = true,
    this.productId,
  });

  AppNotification copyWith({bool? unread}) => AppNotification(
        id: id,
        title: title,
        body: body,
        category: category,
        timeLabel: timeLabel,
        unread: unread ?? this.unread,
        productId: productId,
      );
}

class PromoCode {
  final String code;
  final String title;
  final String description;
  final double discountPercent; // e.g. 0.10 for 10%
  final double flatDiscount; // in USD
  final double minSpend;

  const PromoCode({
    required this.code,
    required this.title,
    required this.description,
    this.discountPercent = 0,
    this.flatDiscount = 0,
    this.minSpend = 0,
  });
}

class EditorialSlide {
  final String eyebrow;
  final String headline;
  final String ctaLabel;
  final String filterCategory;
  final List<String> panelImages;
  final List<Color> gradientColors;

  const EditorialSlide({
    required this.eyebrow,
    required this.headline,
    required this.ctaLabel,
    required this.filterCategory,
    required this.panelImages,
    required this.gradientColors,
  });
}

class CategoryInfo {
  final String name;
  final String subtitle;
  final String image;
  final IconData icon;
  final int itemCount;
  final List<String> subcategories;

  const CategoryInfo({
    required this.name,
    required this.subtitle,
    required this.image,
    required this.icon,
    required this.itemCount,
    required this.subcategories,
  });
}
