import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/fade_slide_route.dart';
import '../../../core/state/load_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/price_formatter.dart';
import '../../../shared/widgets/cart_icon_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lafetch_wordmark.dart';
import '../../../shared/widgets/warning_snackbar.dart';
import '../../cart/models/cart_item.dart';
import '../../cart/providers/cart_provider.dart';
import '../../cart/screens/cart_screen.dart';
import '../../cart/widgets/quantity_stepper.dart';
import '../models/product.dart';
import '../providers/product_details_provider.dart';
import '../widgets/product_details_shimmer.dart';
import '../widgets/product_image_gallery.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    return ChangeNotifierProvider<ProductDetailsProvider>(
      create: (_) =>
          ProductDetailsProvider(productId, initialProduct: initialProduct)
            ..load(),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Padding(
            padding: EdgeInsets.only(left: 4),
            child: LaFetchWordmark(height: 24),
          ),
          actions: const <Widget>[CartIconButton()],
        ),
        body: Consumer<ProductDetailsProvider>(
          builder: (BuildContext context, ProductDetailsProvider provider, _) {
            switch (provider.status) {
              case LoadStatus.initial:
              case LoadStatus.loading:
                return const ProductDetailsShimmer();
              case LoadStatus.failure:
                return ErrorView(
                  message: provider.errorMessage,
                  onRetry: provider.load,
                );
              case LoadStatus.success:
                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final Product product = provider.product!;
                    if (constraints.maxWidth > 800) {
                      return _DesktopProductDetails(product: product);
                    } else {
                      return _ProductDetailsBody(product: product);
                    }
                  },
                );
            }
          },
        ),
        bottomNavigationBar: isDesktop
            ? null
            : Consumer<ProductDetailsProvider>(
                builder: (BuildContext context, ProductDetailsProvider provider, _) {
                  final Product? product = provider.product;
                  if (provider.status != LoadStatus.success || product == null) {
                    return const SizedBox.shrink();
                  }
                  return _CartActionBar(product: product);
                },
              ),
      ),
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  const _ProductDetailsBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ProductImageGallery(productId: product.id, images: product.images),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '✦ NEW IN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  product.category.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            product.title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const Icon(Icons.star_rounded, color: AppColors.accentSoft, size: 17),
              const SizedBox(width: 4),
              Text(
                product.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '(${product.ratingCount} reviews)',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            formatPrice(product.price),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          if (product.isApparel) ...<Widget>[
            const SizedBox(height: 24),
            const _SizeSelector(),
          ],
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'DESCRIPTION',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeSelector extends StatelessWidget {
  const _SizeSelector();

  @override
  Widget build(BuildContext context) {
    final ProductDetailsProvider details =
        context.watch<ProductDetailsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'SELECT SIZE',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ProductDetailsProvider.apparelSizes
              .map(
                (String size) => _SizeChip(
                  label: size,
                  isSelected: details.selectedSize == size,
                  onTap: () => details.selectSize(size),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: 48,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.white : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : AppColors.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// Shows "ADD TO CART" until the current product (+ size) is in the bag,
/// then morphs into a − qty + stepper with a "GO TO CART" shortcut.
class _CartActionBar extends StatelessWidget {
  const _CartActionBar({required this.product, this.inline = false});

  final Product product;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final ProductDetailsProvider details =
        context.watch<ProductDetailsProvider>();
    final CartProvider cart = context.watch<CartProvider>();

    final String? size = product.isApparel ? details.selectedSize : null;
    final int quantity = cart.quantityOf(product.id, size: size);
    final String cartKey = CartItem.keyFor(product.id, size);

    final Widget actions = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) =>
          FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: quantity == 0
          ? SizedBox(
              key: const ValueKey<String>('add-button'),
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _addToCart(context, size),
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: const Text('ADD TO CART'),
              ),
            )
          : Row(
              key: const ValueKey<String>('stepper-row'),
              children: <Widget>[
                QuantityStepper(
                  large: true,
                  quantity: quantity,
                  onIncrement: () => cart.increment(cartKey),
                  onDecrement: () => cart.decrement(cartKey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      FadeSlideRoute<void>(
                        builder: (_) => const CartScreen(),
                      ),
                    ),
                    child: const Text('GO TO CART'),
                  ),
                ),
              ],
            ),
    );

    if (inline) {
      return actions;
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'PRICE',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(child: actions),
          ],
        ),
      ),
    );
  }

  void _addToCart(BuildContext context, String? size) {
    if (product.isApparel && size == null) {
      showWarningSnackBar(context, 'Please select a size first');
      return;
    }
    context.read<CartProvider>().add(product, size: size);
  }
}

class _DesktopProductDetails extends StatelessWidget {
  const _DesktopProductDetails({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Left: Image Gallery
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ProductImageGallery(
                  productId: product.id,
                  images: product.images,
                ),
              ),
            ),
            // Vertical Divider
            Container(
              width: 1,
              color: AppColors.border,
              margin: const EdgeInsets.symmetric(vertical: 24),
            ),
            // Right: Product Details
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '✦ NEW IN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            product.category.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.star_rounded, color: AppColors.accentSoft, size: 17),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${product.ratingCount} reviews)',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                    ),
                    if (product.isApparel) ...<Widget>[
                      const SizedBox(height: 24),
                      const _SizeSelector(),
                    ],
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 20),
                    // Action Box inline on Desktop
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: _CartActionBar(product: product, inline: true),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'DESCRIPTION',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
