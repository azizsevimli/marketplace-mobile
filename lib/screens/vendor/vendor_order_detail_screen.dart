import 'package:flutter/material.dart';

import '../../core/utils/result.dart';
import '../../models/order_item_model.dart';
import '../../models/order_item_status.dart';
import '../../models/product_model.dart';
import '../../services/vendor_service.dart';
import '../../widgets/admin/status_dropdown.dart';

class VendorOrderDetailScreen extends StatefulWidget {
  final String orderId;
  final String storeId;

  const VendorOrderDetailScreen({
    super.key,
    required this.orderId,
    required this.storeId,
  });

  @override
  State<VendorOrderDetailScreen> createState() =>
      _VendorOrderDetailScreenState();
}

class _VendorOrderDetailScreenState extends State<VendorOrderDetailScreen> {
  String get orderId => widget.orderId;
  String get storeId => widget.storeId;

  late List<OrderItemModel> items;
  List<ProductModel> products = [];
  OrderItemStatus? selectedStatus;
  String? errorMessage;
  bool isLoading = false;
  bool isSaving = false;

  Future<void> _saveStatus() async {
    setState(() {
      isSaving = true;
    });
    try {
      if (selectedStatus != null && items.isNotEmpty) {
        final ids = items.map((i) => i.id).toList();

        final Result<List<OrderItemModel>> result =
            await VendorService.updateOrderItems(
              data: {'ids': ids, 'status': selectedStatus!.value},
            );

        switch (result) {
          case Ok<List<OrderItemModel>>():
            setState(() => selectedStatus = selectedStatus);
          case Error<List<OrderItemModel>>():
            setState(() {
              errorMessage = result.error.toString();
              isSaving = false;
            });
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isSaving = false);
    }
  }

  Future<void> fetchOrderItems() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final Result<List<OrderItemModel>> result =
          await VendorService.getOrderItems(
            orderId: orderId,
            data: {'storeId': storeId},
          );
      switch (result) {
        case Ok<List<OrderItemModel>>():
          setState(() => items = result.value);
          fetchOrderProducts();
        case Error<List<OrderItemModel>>():
          setState(() {
            errorMessage = result.error.toString();
            isLoading = false;
          });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> fetchOrderProducts() async {
    setState(() => products = []);
    try {
      for (int i = 0; i < items.length; i++) {
        final Result<ProductModel> result =
            await VendorService.getProductDetail(items[i].productId);
        switch (result) {
          case Ok<ProductModel>():
            products.add(result.value);
          case Error<ProductModel>():
            setState(() => errorMessage = result.error.toString());
            break;
        }
      }
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchOrderItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('#${orderId.substring(0, 8).toUpperCase()}')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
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
                  onPressed: fetchOrderItems,
                  child: const Text('Yeniden Dene'),
                ),
              ],
            ),
          ),
        );
      } else {
        if (items.isEmpty) {
          return const Center(child: Text('Ürünler bulunamıyor.'));
        } else {
          return _buildBodyContent();
        }
      }
    }
  }

  RefreshIndicator _buildBodyContent() {
    return RefreshIndicator(
      onRefresh: fetchOrderItems,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildOrderCard(items),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final product = products[index];
                return _buildItemCard(item, product);
              },
            ),
          ],
        ),
      ),
    );
  }

  Card _buildOrderCard(List<OrderItemModel> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16.0,
          children: [
            Text('Sipariş ID: #$orderId'),
            StatusDropdown<OrderItemStatus>(
              selectedStatus: items[0].status,
              onSelected: (value) {
                setState(() => selectedStatus = value);
              },
              statusList: _statusList(items[0].status),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isSaving ? null : _saveStatus,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : const Text('Durumu Kaydet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Card _buildItemCard(OrderItemModel item, ProductModel product) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.title,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('Birim Fiyat: ${item.unitPrice} ₺'),
            const Divider(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16.0,
              children: [
                Image.network(
                  product.productImages[0].imageUrl,
                  width: 120,
                  height: 75,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Adet: ${item.quantity}'),
                    Text('Toplam Fiyat: ${item.totalPrice} ₺'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<DropdownMenuEntry<OrderItemStatus>> _statusList(OrderItemStatus status) {
    switch (status) {
      case OrderItemStatus.pending:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.pending,
            label: OrderItemStatus.pending.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.confirmed,
            label: OrderItemStatus.confirmed.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.preparing,
            label: OrderItemStatus.preparing.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.cancelled,
            label: OrderItemStatus.cancelled.label,
          ),
        ];
      case OrderItemStatus.confirmed:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.confirmed,
            label: OrderItemStatus.confirmed.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.preparing,
            label: OrderItemStatus.preparing.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.cancelled,
            label: OrderItemStatus.cancelled.label,
          ),
        ];
      case OrderItemStatus.preparing:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.preparing,
            label: OrderItemStatus.preparing.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.shipped,
            label: OrderItemStatus.shipped.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.cancelled,
            label: OrderItemStatus.cancelled.label,
          ),
        ];
      case OrderItemStatus.shipped:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.shipped,
            label: OrderItemStatus.shipped.label,
          ),
          DropdownMenuEntry(
            value: OrderItemStatus.completed,
            label: OrderItemStatus.completed.label,
          ),
        ];
      case OrderItemStatus.completed:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.completed,
            label: OrderItemStatus.completed.label,
          ),
        ];
      case OrderItemStatus.cancelled:
        return [
          DropdownMenuEntry(
            value: OrderItemStatus.cancelled,
            label: OrderItemStatus.cancelled.label,
          ),
        ];
    }
  }
}
