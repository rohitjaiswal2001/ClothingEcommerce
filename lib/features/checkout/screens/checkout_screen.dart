import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/fade_slide_route.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/price_formatter.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/payment_method.dart';
import '../models/shipping_address.dart';
import '../widgets/payment_method_tile.dart';
import 'order_confirmation_screen.dart';
import '../../../shared/widgets/warning_snackbar.dart';

/// Collects a shipping address and payment method, then places a mock order.
/// Nothing is sent anywhere — Fake Store has no checkout endpoint — this is
/// a UI-only flow that ends by clearing the session cart.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _submitted = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressLine1Controller = TextEditingController();
  final TextEditingController _addressLine2Controller = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardExpiryController = TextEditingController();
  final TextEditingController _cardCvvController = TextEditingController();
  final TextEditingController _upiIdController = TextEditingController();

  PaymentMethod? _selectedPaymentMethod;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  void _placeOrder(CartProvider cart) {
    setState(() {
      _submitted = true;
    });
    final bool formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return;

    if (_selectedPaymentMethod == null) {
      showWarningSnackBar(context, 'Please select a payment method');
      return;
    }

    final ShippingAddress address = ShippingAddress(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      addressLine1: _addressLine1Controller.text.trim(),
      addressLine2: _addressLine2Controller.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _pincodeController.text.trim(),
    );

    final int itemCount = cart.totalQuantity;
    final double total = cart.subtotal;
    cart.clear();

    Navigator.of(context).pushReplacement(
      FadeSlideRoute<void>(
        builder: (_) => OrderConfirmationScreen(
          address: address,
          paymentMethod: _selectedPaymentMethod!,
          itemCount: itemCount,
          total: total,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                if (constraints.maxWidth > 800) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Left Column: Forms and Payments
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const _SectionLabel('SHIPPING ADDRESS'),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Phone number',
                                ),
                                validator: (String? v) {
                                  final String digits = (v ?? '').trim();
                                  if (digits.isEmpty) return 'Required';
                                  if (!RegExp(r'^\d{10}$').hasMatch(digits)) {
                                    return 'Enter a valid 10-digit number';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _addressLine1Controller,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Address line 1',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _addressLine2Controller,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Address line 2 (optional)',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: TextFormField(
                                      controller: _cityController,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        labelText: 'City',
                                      ),
                                      validator: (String? v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _stateController,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        labelText: 'State',
                                      ),
                                      validator: (String? v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _pincodeController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Pincode',
                                ),
                                validator: (String? v) {
                                  final String digits = (v ?? '').trim();
                                  if (digits.isEmpty) return 'Required';
                                  if (!RegExp(r'^\d{6}$').hasMatch(digits)) {
                                    return 'Enter a valid 6-digit pincode';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 28),
                              const _SectionLabel('PAYMENT METHOD'),
                              const SizedBox(height: 12),
                              ...PaymentMethod.values.map(
                                (PaymentMethod method) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    children: <Widget>[
                                      PaymentMethodTile(
                                        method: method,
                                        isSelected:
                                            _selectedPaymentMethod == method,
                                        onTap: () => setState(
                                          () => _selectedPaymentMethod = method,
                                        ),
                                      ),
                                      if (_selectedPaymentMethod == method &&
                                          method == PaymentMethod.card)
                                        _buildCardDetails(),
                                      if (_selectedPaymentMethod == method &&
                                          method == PaymentMethod.upi)
                                        _buildUpiDetails(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Divider
                      Container(
                        width: 1,
                        color: AppColors.border,
                        margin: const EdgeInsets.symmetric(vertical: 24),
                      ),
                      // Right Column: Summary Card and Action Button
                      Expanded(
                        flex: 4,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const _SectionLabel('ORDER SUMMARY'),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  children: <Widget>[
                                    _summaryRow(
                                      '${cart.totalQuantity} ${cart.totalQuantity == 1 ? 'item' : 'items'}',
                                      formatPrice(cart.subtotal),
                                    ),
                                    const SizedBox(height: 8),
                                    _summaryRow(
                                      'Shipping',
                                      'FREE',
                                      valueColor: AppColors.accentSoft,
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Divider(height: 1),
                                    ),
                                    _summaryRow(
                                      'Total',
                                      formatPrice(cart.subtotal),
                                      isTotal: true,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _placeOrder(cart),
                                  child: Text(
                                    'PLACE ORDER — ${formatPrice(cart.subtotal)}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const _SectionLabel('SHIPPING ADDRESS'),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Phone number',
                          ),
                          validator: (String? v) {
                            final String digits = (v ?? '').trim();
                            if (digits.isEmpty) return 'Required';
                            if (!RegExp(r'^\d{10}$').hasMatch(digits)) {
                              return 'Enter a valid 10-digit number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressLine1Controller,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Address line 1',
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressLine2Controller,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Address line 2 (optional)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextFormField(
                                controller: _cityController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'City',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _stateController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'State',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _pincodeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Pincode',
                          ),
                          validator: (String? v) {
                            final String digits = (v ?? '').trim();
                            if (digits.isEmpty) return 'Required';
                            if (!RegExp(r'^\d{6}$').hasMatch(digits)) {
                              return 'Enter a valid 6-digit pincode';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 28),
                        const _SectionLabel('PAYMENT METHOD'),
                        const SizedBox(height: 12),
                        ...PaymentMethod.values.map(
                          (PaymentMethod method) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Column(
                              children: <Widget>[
                                PaymentMethodTile(
                                  method: method,
                                  isSelected: _selectedPaymentMethod == method,
                                  onTap: () => setState(
                                    () => _selectedPaymentMethod = method,
                                  ),
                                ),
                                if (_selectedPaymentMethod == method &&
                                    method == PaymentMethod.card)
                                  _buildCardDetails(),
                                if (_selectedPaymentMethod == method &&
                                    method == PaymentMethod.upi)
                                  _buildUpiDetails(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const _SectionLabel('ORDER SUMMARY'),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: <Widget>[
                              _summaryRow(
                                '${cart.totalQuantity} ${cart.totalQuantity == 1 ? 'item' : 'items'}',
                                formatPrice(cart.subtotal),
                              ),
                              const SizedBox(height: 8),
                              _summaryRow(
                                'Shipping',
                                'FREE',
                                valueColor: AppColors.accentSoft,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1),
                              ),
                              _summaryRow(
                                'Total',
                                formatPrice(cart.subtotal),
                                isTotal: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: isDesktop
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _placeOrder(cart),
                    child: Text('PLACE ORDER — ${formatPrice(cart.subtotal)}'),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildCardDetails() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8, left: 4, right: 4),
      child: Column(
        children: <Widget>[
          TextFormField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Card Number'),
            validator: (String? v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (v.trim().length < 15) return 'Invalid card number';
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: _cardExpiryController,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [_ExpiryDateFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Expiry (MM/YY)',
                  ),
                  validator: (String? v) {
                    final String val = (v ?? '').trim();
                    if (val.isEmpty) return 'Required';
                    if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(val)) {
                      return 'Invalid Expiry';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _cardCvvController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'CVV'),
                  validator: (String? v) {
                    final String val = (v ?? '').trim();
                    if (val.isEmpty) return 'Required';
                    if (!RegExp(r'^\d{3}$').hasMatch(val))
                      return 'Must be 3 digits';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpiDetails() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8, left: 4, right: 4),
      child: TextFormField(
        controller: _upiIdController,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(labelText: 'UPI ID (e.g. name@bank)'),
        validator: (String? v) {
          if (v == null || v.trim().isEmpty) return 'Required';
          if (!v.contains('@')) return 'Invalid UPI ID';
          return null;
        },
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color? valueColor,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: isTotal ? 13 : 12.5,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: isTotal ? 1.5 : 0,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: isTotal ? 19 : 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll('/', '');
    if (newText.length > 4) {
      newText = newText.substring(0, 4);
    }

    if (newText.length >= 3) {
      newText = '${newText.substring(0, 2)}/${newText.substring(2)}';
    } else if (newText.length == 2 && oldValue.text.length == 1) {
      newText = '$newText/';
    } else if (newText.length == 2 &&
        oldValue.text.length == 3 &&
        oldValue.text.endsWith('/')) {
      // Allowed deleting slash
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
