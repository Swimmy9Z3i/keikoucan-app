import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../main.dart' show firebaseInitialized;
import '../models/customer.dart';
import '../models/sales_record.dart';

class FirestoreService {
  static FirebaseFirestore get _db {
    if (!firebaseInitialized) {
      throw StateError('Firebase未初期化: flutterfire configure を実行してください');
    }
    return FirebaseFirestore.instance;
  }

  /// 今日の販売統計（件数・数量合計）
  static Future<Map<String, dynamic>> getTodayStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    try {
      final snapshot = await _db
          .collection('sales_records')
          .where('purchasedAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('purchasedAt',
              isLessThan: Timestamp.fromDate(endOfDay))
          .get();
      final records =
          snapshot.docs.map((d) => SalesRecord.fromFirestore(d)).toList();
      final totalQuantity =
          records.fold<double>(0, (acc, r) => acc + r.quantity);
      return {'count': records.length, 'totalQuantity': totalQuantity};
    } catch (e) {
      debugPrint('getTodayStats error: $e');
      return {'count': 0, 'totalQuantity': 0.0};
    }
  }

  /// 顧客の全件取得後クライアント側でフィルタリング（氏名・住所・電話番号）
  static Future<List<Customer>> searchCustomers(String query) async {
    if (query.isEmpty) return [];
    try {
      final snapshot = await _db.collection('customers').get();
      final all =
          snapshot.docs.map((d) => Customer.fromFirestore(d)).toList();
      return all
          .where((c) =>
              c.name.contains(query) ||
              c.address.contains(query) ||
              c.phone.contains(query))
          .toList();
    } catch (e) {
      debugPrint('searchCustomers error: $e');
      return [];
    }
  }

  /// 顧客を作成、または既存顧客（氏名＋電話番号が一致）を更新してIDを返す
  static Future<String> createOrUpdateCustomer({
    required String name,
    required String address,
    required String phone,
  }) async {
    final snapshot = await _db
        .collection('customers')
        .where('name', isEqualTo: name)
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final docId = snapshot.docs.first.id;
      await _db.collection('customers').doc(docId).update({
        'address': address,
        'updatedAt': Timestamp.now(),
      });
      return docId;
    } else {
      final now = Timestamp.now();
      final docRef = await _db.collection('customers').add({
        'name': name,
        'address': address,
        'phone': phone,
        'createdAt': now,
        'updatedAt': now,
      });
      return docRef.id;
    }
  }

  /// 販売記録を作成してIDを返す
  static Future<String> createSalesRecord({
    required String customerId,
    required String customerName,
    String postalCode = '',
    required String address,
    required String phone,
    required DateTime purchasedAt,
    required String fuelType,
    required double quantity,
    required String purpose,
    required String staffName,
    String managerName = '',
  }) async {
    final docRef = await _db.collection('sales_records').add({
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
      'createdAt': Timestamp.now(),
    });
    return docRef.id;
  }

  /// 販売記録一覧を取得（日付範囲・氏名フィルタ）
  ///
  /// 注意: startDate と endDate を同時に指定する場合、Firestoreに
  /// purchasedAt の複合インデックスが必要です。
  /// Firestoreコンソールでエラーリンクが表示されたらそこからインデックスを作成してください。
  static Future<List<SalesRecord>> getSalesRecords({
    DateTime? startDate,
    DateTime? endDate,
    String? nameFilter,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _db
          .collection('sales_records')
          .orderBy('purchasedAt', descending: true);

      if (startDate != null) {
        query = query.where('purchasedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }
      if (endDate != null) {
        final endOfDay = DateTime(
            endDate.year, endDate.month, endDate.day, 23, 59, 59);
        query = query.where('purchasedAt',
            isLessThanOrEqualTo: Timestamp.fromDate(endOfDay));
      }

      final snapshot = await query.get();
      var records =
          snapshot.docs.map((d) => SalesRecord.fromFirestore(d)).toList();

      if (nameFilter != null && nameFilter.isNotEmpty) {
        records =
            records.where((r) => r.customerName.contains(nameFilter)).toList();
      }
      return records;
    } catch (e) {
      debugPrint('getSalesRecords error: $e');
      return [];
    }
  }

  /// 販売記録1件を取得
  static Future<SalesRecord?> getSalesRecord(String id) async {
    try {
      final doc =
          await _db.collection('sales_records').doc(id).get();
      if (doc.exists) return SalesRecord.fromFirestore(doc);
      return null;
    } catch (e) {
      debugPrint('getSalesRecord error: $e');
      return null;
    }
  }
}
