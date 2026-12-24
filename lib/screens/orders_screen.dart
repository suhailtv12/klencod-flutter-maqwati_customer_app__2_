import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        backgroundColor: state.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: state.fetchProfileAndOrders,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: state.myOrders.isEmpty
          ? const Center(
              child: Text(
                'لا توجد طلبات حتى الآن',
                style: TextStyle(color: Colors.black54, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: state.myOrders.length,
              itemBuilder: (context, i) {
                final o = state.myOrders[i];
                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE5EAE7)),
                  ),
                  child: ListTile(
                    title: Text('طلب #${o.orderNumber} • ${o.status}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                        '${o.itemsSummary}
المندوب: ${o.driverName} • ${o.total.toStringAsFixed(0)} ريال'),
                    isThreeLine: true,
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderTrackingScreen(
                              orderId: o.id,
                              orderNumber: o.orderNumber,
                              primaryColor: state.primaryColor,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('تتبع'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
