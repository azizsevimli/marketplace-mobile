import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/utils/result.dart';
import '../../models/order_item_status.dart';
import '../../services/vendor_service.dart';

class VendorOrdersScreen extends StatefulWidget {
  final String storeId;
  const VendorOrdersScreen({super.key, required this.storeId});

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> {
  String get storeId => widget.storeId;
  late List<Map<String, dynamic>> orderList;

  bool _isLoading = false;
  String? errorMessage;

  Future<void> fetchOrders() async {
    setState(() {
      _isLoading = true;
      errorMessage = null;
    });
    try {
      final Result<List<Map<String, dynamic>>> result =
          await VendorService.getOrders(id: storeId);

      switch (result) {
        case Ok<List<Map<String, dynamic>>>():
          setState(() => orderList = result.value);
        case Error<List<Map<String, dynamic>>>():
          setState(() => errorMessage = result.error.toString());
      }
    } catch (e) {
      debugPrint(e.toString());
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Siparişler')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else {
      if (errorMessage != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Hata: $errorMessage', textAlign: TextAlign.justify),
                ElevatedButton(
                  onPressed: fetchOrders,
                  child: const Text('Yeniden Dene'),
                ),
              ],
            ),
          ),
        );
      } else {
        if (orderList.isEmpty) {
          return const Center(child: Text('Henüz siparişiniz bulunmuyor.'));
        } else {
          return RefreshIndicator(
            onRefresh: fetchOrders,
            child: ListView.builder(
              itemCount: orderList.length,
              itemBuilder: (context, index) {
                final order = orderList[index];
                final date = DateFormat(
                  'dd MMMM yyyy - HH.mm (UTC)',
                  'tr_TR',
                ).format(DateTime.parse(order['created_at']));
                return ListTile(
                  leading: _buildLeadingIcon(order['status']),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${order['order_id'].substring(0, 8).toUpperCase()}',
                      ),
                      Text('${order['total_price']} ₺'),
                    ],
                  ),
                  subtitle: Text(
                    '$date - ${order['product_count']} farklı ürün',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => context.push(
                    '/vendor/order/${order['order_id']}',
                    extra: {'storeId': storeId},
                  ),
                );
              },
            ),
          );
        }
      }
    }
  }

  Icon _buildLeadingIcon(String value) {
    final OrderItemStatus status = OrderItemStatus.fromApi(value);
    switch (status) {
      case OrderItemStatus.pending:
      case OrderItemStatus.confirmed:
        return const Icon(Icons.pending_outlined, color: Colors.amber);
      case OrderItemStatus.preparing:
        return const Icon(Icons.inventory_2_outlined, color: Colors.amber);
      case OrderItemStatus.shipped:
        return const Icon(Icons.local_shipping_outlined, color: Colors.amber);
      case OrderItemStatus.completed:
        return const Icon(Icons.check_box_outlined, color: Colors.green);
      case OrderItemStatus.cancelled:
        return const Icon(
          Icons.indeterminate_check_box_outlined,
          color: Colors.red,
        );
    }
  }
}
