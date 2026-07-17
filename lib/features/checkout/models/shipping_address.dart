class ShippingAddress {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.state,
    required this.pincode,
  });

  final String fullName;
  final String phone;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String pincode;

  String get singleLine {
    final String line2 = addressLine2.isEmpty ? '' : ', $addressLine2';
    return '$addressLine1$line2, $city, $state $pincode';
  }
}
