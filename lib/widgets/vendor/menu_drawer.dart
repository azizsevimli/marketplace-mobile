import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VendorMenuDrawer extends StatelessWidget {
  final String storeId;

  const VendorMenuDrawer({super.key, required this.storeId});

  List<({String title, String route})> get _menuList => [
    (title: 'Ürünler', route: '/vendor/products/$storeId'),
    (title: 'Siparişler', route: '/vendor/orders/$storeId'),
    (title: 'Profil', route: '/vendor/profile/$storeId'),
    (title: 'İstatistikler', route: '/vendor/stats/$storeId'),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue.shade300),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                'Marketplace',
                style: Theme.of(context).textTheme.headlineMedium!
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _menuList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_menuList[index].title),
                  onTap: () => context.push(_menuList[index].route),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
