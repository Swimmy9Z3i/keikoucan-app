import 'package:cloud_firestore/cloud_firestore.dart';

class SalesRecord {
  final String id;
  final String customerId;
  final String customerName;
  final String postalCode;
  final String address;
  final String phone;
  final DateTime purchasedAt;
  final String fuelType;
  final double quantity;
  final String purpose;
  final String staffName;
  final String managerName;
  final DateTime createdAt;

  SalesRecord({
    required this.id,
    required this.customerId,
    required this.customerName,
    this.postalCode = '',
    required this.address,
    required this.phone,
    required this.purchasedAt,
    required this.fuelType,
    required this.quantity,
    required this.purpose,
    required this.staffName,
    this.managerName = '',
    required this.createdAt,
  });

  factory SalesRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SalesRecord(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      postalCode: data['postalCode'] ?? '',
      address: data['address'] ?? '',
      phone: data['phone'] ?? '',
      purchasedAt:
          (data['purchasedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fuelType: data['fuelType'] ?? 'ガソリン',
      quantity: (data['quantity'] as num?)?.toDouble() ?? 0.0,
      purpose: data['purpose'] ?? '',
      staffName: data['staffName'] ?? '',
      managerName: data['managerName'] ?? '',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerId': customerId,
      'customerName': customerName,
      'postalCode': postalCode,
      'address': address,
      'phone': phone,
      'purchasedAt': Timestamp.fromDate(purchasedAt),
      'fuelType': fuelType,
      'quantity': quantity,
      'purpose': purpose,
      'staffName': staffName,
      'managerName': managerName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
