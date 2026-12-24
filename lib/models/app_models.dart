class AppSettingsModel {
  final String appName;
  final String tagline;
  final String logoUrl;
  final String heroBannerUrl;
  final String primaryColorHex;
  final String supportWhatsapp;
  final String announcementText;
  final double defaultDeliveryFee;

  const AppSettingsModel({
    this.appName = 'مقوتي',
    this.tagline = 'توصيل سريع .. من عندنا إليكم ..',
    this.logoUrl = '',
    this.heroBannerUrl = '',
    this.primaryColorHex = '#0B7A3E',
    this.supportWhatsapp = '+967770000000',
    this.announcementText = '',
    this.defaultDeliveryFee = 1000,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> j) {
    return AppSettingsModel(
      appName: j['app_name']?.toString() ?? 'مقوتي',
      tagline: j['tagline']?.toString() ?? 'توصيل سريع .. من عندنا إليكم ..',
      logoUrl: j['logo_url']?.toString() ?? '',
      heroBannerUrl: j['hero_banner_url']?.toString() ?? '',
      primaryColorHex: j['primary_color']?.toString() ?? '#0B7A3E',
      supportWhatsapp: j['support_whatsapp']?.toString() ?? '+967770000000',
      announcementText: j['announcement_text']?.toString() ?? '',
      defaultDeliveryFee: (j['default_delivery_fee'] as num?)?.toDouble() ?? 1000,
    );
  }
}

class ProductModel {
  final String id;
  final String name;
  final String category;
  final String origin;
  final double price;
  final int stock;
  final bool isAvailable;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.origin,
    required this.price,
    required this.stock,
    required this.isAvailable,
  });

  factory ProductModel.fromJson(Map<String, dynamic> j) {
    return ProductModel(
      id: j['id'].toString(),
      name: j['name']?.toString() ?? '',
      category: j['category']?.toString() ?? 'عام',
      origin: j['origin']?.toString() ?? '',
      price: (j['price'] as num?)?.toDouble() ?? 0,
      stock: (j['stock'] as num?)?.toInt() ?? 0,
      isAvailable: j['is_available'] == true,
    );
  }
}

class CartItem {
  final ProductModel product;
  int qty;

  CartItem({required this.product, this.qty = 1});

  double get subtotal => product.price * qty;
}

class CustomerOrderModel {
  final String id;
  final String orderNumber;
  final String city;
  final String itemsSummary;
  final double total;
  final String status;
  final String driverName;
  final String createdAt;

  const CustomerOrderModel({
    required this.id,
    required this.orderNumber,
    required this.city,
    required this.itemsSummary,
    required this.total,
    required this.status,
    required this.driverName,
    required this.createdAt,
  });

  factory CustomerOrderModel.fromJson(Map<String, dynamic> j) {
    final dt = j['created_at']?.toString() ?? '';
    return CustomerOrderModel(
      id: j['id'].toString(),
      orderNumber: j['order_number']?.toString() ?? '',
      city: j['city']?.toString() ?? '',
      itemsSummary: j['items_summary']?.toString() ?? '',
      total: (j['total'] as num?)?.toDouble() ?? 0,
      status: j['status']?.toString() ?? 'قيد الانتظار',
      driverName: j['driver_name']?.toString() ?? 'لم يُعيّن بعد',
      createdAt: dt.length >= 16 ? dt.substring(0, 16) : dt,
    );
  }
}
