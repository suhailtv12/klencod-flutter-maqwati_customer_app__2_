import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'order_tracking_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cityCtrl = TextEditingController(text: 'المكلا');
  String _payment = 'عند الاستلام';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<Position?> _getLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('سلة الطلب'),
        backgroundColor: state.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: state.cart.isEmpty
          ? const Center(
              child: Text(
                'سلتك فارغة حالياً',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...state.cart.map((item) => Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFE5EAE7)),
                      ),
                      child: ListTile(
                        title: Text(item.product.name,
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            '${item.product.price.toStringAsFixed(0)} × ${item.qty} = ${item.subtotal.toStringAsFixed(0)} ريال'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => state.decreaseCart(item.product.id),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${item.qty}',
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                            IconButton(
                              onPressed: () => state.addToCart(item.product),
                              icon: Icon(Icons.add_circle_outline,
                                  color: state.primaryColor),
                            ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 12),
                TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'المدينة / الحي',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _payment,
                  decoration: const InputDecoration(
                    labelText: 'طريقة الدفع',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'عند الاستلام', child: Text('الدفع عند الاستلام')),
                    DropdownMenuItem(
                        value: 'المحفظة', child: Text('رصيد المحفظة')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _payment = v);
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5EAE7)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('المجموع الفرعي'),
                          Text('${state.cartSubtotal.toStringAsFixed(0)} ريال'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('رسوم التوصيل'),
                          Text(
                              '${state.settings.defaultDeliveryFee.toStringAsFixed(0)} ريال'),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الإجمالي',
                              style: TextStyle(fontWeight: FontWeight.w900)),
                          Text(
                            '${state.cartTotal.toStringAsFixed(0)} ريال',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: state.primaryColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            setState(() => _isSubmitting = true);
                            try {
                              final pos = await _getLocation();
                              final created = await state.submitOrder(
                                city: _cityCtrl.text.trim(),
                                paymentMethod: _payment,
                                lat: pos?.latitude,
                                lng: pos?.longitude,
                              );
                              if (created != null && context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => OrderTrackingScreen(
                                      orderId: created['id'].toString(),
                                      orderNumber:
                                          created['order_number'].toString(),
                                      primaryColor: state.primaryColor,
                                    ),
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isSubmitting = false);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded),
                    label: const Text('تأكيد وإرسال الطلب'),
                  ),
                ),
              ],
            ),
    );
  }
}
