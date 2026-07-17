import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MY CART'),
        actions: <Widget>[
          Consumer<CartProvider>(
            builder: (BuildContext context, CartProvider cart, _) {
              if (cart.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _confirmClear(context, cart),
                child: const Text(
                  'CLEAR',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (BuildContext context, CartProvider cart, _) {
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              subtitle: 'Looks like you haven\'t added anything yet.\nGo find something you love.',
              actionLabel: 'START SHOPPING',
              onAction: () => Navigator.of(context).pop(),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  if (constraints.maxWidth > 800) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Left: Cart items list
                        Expanded(
                          flex: 6,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: cart.items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (BuildContext context, int index) =>
                                CartItemTile(item: cart.items[index]),
                          ),
                        ),
                        // Right: Cart Summary Card
                        Expanded(
                          flex: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Card(
                              color: AppColors.card,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: CartSummary(
                                  subtotal: cart.subtotal,
                                  itemCount: cart.totalQuantity,
                                  isInline: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: cart.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) =>
                          CartItemTile(item: cart.items[index]),
                    );
                  }
                },
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: isDesktop
          ? null
          : Consumer<CartProvider>(
              builder: (BuildContext context, CartProvider cart, _) {
                if (cart.isEmpty) return const SizedBox.shrink();
                return CartSummary(
                  subtotal: cart.subtotal,
                  itemCount: cart.totalQuantity,
                );
              },
            ),
    );
  }

  Future<void> _confirmClear(BuildContext context, CartProvider cart) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear cart?', style: TextStyle(fontSize: 17)),
        content: const Text(
          'This removes every item from your cart.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('KEEP ITEMS',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('CLEAR', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed ?? false) cart.clear();
  }
}
