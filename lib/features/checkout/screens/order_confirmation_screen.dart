import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/price_formatter.dart';
import '../../products/providers/product_provider.dart';
import '../../products/screens/product_listing_screen.dart';
import '../models/payment_method.dart';
import '../models/shipping_address.dart';

/// Mock order success screen. The order id is generated locally — there is
/// no backend to persist it — but the flow (confirmation, delivery estimate,
/// continue shopping) mirrors a real checkout.
class OrderConfirmationScreen extends StatefulWidget {
  OrderConfirmationScreen({
    super.key,
    required this.address,
    required this.paymentMethod,
    required this.itemCount,
    required this.total,
  }) : orderId = _generateOrderId(),
       estimatedDelivery = DateTime.now().add(const Duration(days: 4));

  final ShippingAddress address;
  final PaymentMethod paymentMethod;
  final int itemCount;
  final double total;
  final String orderId;
  final DateTime estimatedDelivery;

  static String _generateOrderId() {
    final int stamp = DateTime.now().millisecondsSinceEpoch % 1000000;
    return 'LF-${stamp.toString().padLeft(6, '0')}';
  }

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _continueShopping(BuildContext context) {
    context.read<ProductProvider>().selectCategory(null);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const ProductListingScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: <Widget>[
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ORDER PLACED!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                'Your order #${widget.orderId} has been placed successfully.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _row('Order ID', widget.orderId),
                    const SizedBox(height: 12),
                    _row('Items', '${widget.itemCount}'),
                    const SizedBox(height: 12),
                    _row('Payment', widget.paymentMethod.label),
                    const SizedBox(height: 12),
                    _row('Estimated delivery', _formatDate(widget.estimatedDelivery)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1),
                    ),
                    const Text(
                      'DELIVERING TO',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.address.fullName,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.address.singleLine,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5, height: 1.4),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          'TOTAL PAID',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 1),
                        ),
                        Text(
                          formatPrice(widget.total),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _continueShopping(context),
                  child: const Text('CONTINUE SHOPPING'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
