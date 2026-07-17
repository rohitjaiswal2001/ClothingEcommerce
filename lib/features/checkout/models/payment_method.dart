import 'package:flutter/material.dart';

enum PaymentMethod {
  cashOnDelivery,
  card,
  upi;

  String get label => switch (this) {
        PaymentMethod.cashOnDelivery => 'Cash on Delivery',
        PaymentMethod.card => 'Credit / Debit Card',
        PaymentMethod.upi => 'UPI',
      };

  String get subtitle => switch (this) {
        PaymentMethod.cashOnDelivery => 'Pay when your order arrives',
        PaymentMethod.card => 'Visa, Mastercard, RuPay',
        PaymentMethod.upi => 'Google Pay, PhonePe, Paytm',
      };

  IconData get icon => switch (this) {
        PaymentMethod.cashOnDelivery => Icons.payments_outlined,
        PaymentMethod.card => Icons.credit_card_outlined,
        PaymentMethod.upi => Icons.qr_code_scanner_outlined,
      };
}
