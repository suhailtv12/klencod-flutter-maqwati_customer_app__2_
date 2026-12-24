import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_models.dart';

class AppState extends ChangeNotifier {
  final SupabaseClient _sb = Supabase.instance.client;

  AppSettingsModel settings = const AppSettingsModel();
  List<String> categories = [];
  List<ProductModel> products = [];
  List<CustomerOrderModel> myOrders = [];
  List<CartItem> cart = [];

  String selectedCategory = 'الكل';
  String customerName = '';
  String customerPhone = '';
  bool isLoading = false;
  String? errorMessage;

  Color get primaryColor {
    final clean = settings.primaryColorHex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return const Color(0xFF0B7A3E);
  }

  bool get isLoggedIn => _sb.auth.currentSession != null;

  double get cartSubtotal =>
      cart.fold<double>(0, (sum, item) => sum + item.subtotal);

  double get cartTotal =>
      cart.isEmpty ? 0 : cartSubtotal + settings.defaultDeliveryFee;

  int get cartCount => cart.fold<int>(0, (sum, item) => sum + item.qty);

  List<ProductModel> get filteredProducts {
    return products.where((p) {
      if (!p.isAvailable) return false;
      if (selectedCategory == 'الكل') return true;
      return p.category == selectedCategory;
    }).toList();
  }

  Future<void> initializeData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final settingsRes = await _sb
          .from('app_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();
      if (settingsRes != null) {
        settings = AppSettingsModel.fromJson(settingsRes);
      }

      final catRes = await _sb
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      categories = ['الكل'];
      for (final row in catRes) {
        final name = row['name']?.toString() ?? '';
        if (name.isNotEmpty) categories.add(name);
      }

      final prodRes = await _sb
          .from('products')
          .select()
          .order('created_at', ascending: false);
      products =
          prodRes.map<ProductModel>((e) => ProductModel.fromJson(e)).toList();

      if (isLoggedIn) {
        await fetchProfileAndOrders();
      }
    } catch (e) {
      errorMessage = 'تعذر تحميل البيانات من الخادم، تحقق من الاتصال.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfileAndOrders() async {
    final user = _sb.auth.currentUser;
    if (user == null) return;

    try {
      final profile = await _sb
          .from('customers')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (profile != null) {
        customerName = profile['name']?.toString() ?? '';
        customerPhone = profile['phone']?.toString() ?? '';
      }

      if (customerPhone.isNotEmpty) {
        final ordRes = await _sb
            .from('orders')
            .select()
            .eq('customer_phone', customerPhone)
            .order('created_at', ascending: false);
        myOrders = ordRes
            .map<CustomerOrderModel>((e) => CustomerOrderModel.fromJson(e))
            .toList();
      }
      notifyListeners();
    } catch (_) {}
  }

  void setCategory(String cat) {
    selectedCategory = cat;
    notifyListeners();
  }

  void addToCart(ProductModel p) {
    final idx = cart.indexWhere((c) => c.product.id == p.id);
    if (idx >= 0) {
      cart[idx].qty++;
    } else {
      cart.add(CartItem(product: p));
    }
    notifyListeners();
  }

  void decreaseCart(String productId) {
    final idx = cart.indexWhere((c) => c.product.id == productId);
    if (idx >= 0) {
      if (cart[idx].qty > 1) {
        cart[idx].qty--;
      } else {
        cart.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  Future<Map<String, dynamic>?> submitOrder({
    required String city,
    required String paymentMethod,
    required double? lat,
    required double? lng,
  }) async {
    if (cart.isEmpty) return null;
    final orderNum = 'MQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final summary =
        cart.map((c) => '${c.product.name} × ${c.qty}').join('، ');

    final inserted = await _sb
        .from('orders')
        .insert({
          'order_number': orderNum,
          'customer_name': customerName.isEmpty ? 'عميل مقوتي' : customerName,
          'customer_phone': customerPhone,
          'city': city,
          'items_summary': summary,
          'total': cartTotal,
          'payment_method': paymentMethod,
          'status': 'قيد الانتظار',
          'driver_name': 'لم يُعيّن بعد',
          'customer_lat': lat,
          'customer_lng': lng,
        })
        .select()
        .single();

    cart.clear();
    await fetchProfileAndOrders();
    return inserted;
  }

  Future<void> logout() async {
    await _sb.auth.signOut();
    myOrders.clear();
    cart.clear();
    customerName = '';
    customerPhone = '';
    notifyListeners();
  }
}
