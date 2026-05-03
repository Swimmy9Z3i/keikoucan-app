import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/customer.dart';
import '../services/firestore_service.dart';
import 'record_detail_screen.dart';

class NewSaleScreen extends StatefulWidget {
  /// 顧客検索から遷移した場合に渡す既存顧客情報
  final Customer? prefillCustomer;

  const NewSaleScreen({super.key, this.prefillCustomer});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _purchasedAt;
  final _nameController = TextEditingController();
  final _zipController = TextEditingController();
  final _autoAddressController = TextEditingController(); // 都道府県・市区町村
  final _streetController = TextEditingController(); // 番地・建物名
  final _phoneController = TextEditingController();
  String _fuelType = 'ガソリン';
  final _quantityController = TextEditingController();
  final _purposeController = TextEditingController();
  String? _staffName;
  final _staffOtherController = TextEditingController();
  String? _managerName;
  bool _saving = false;
  bool _fetchingAddress = false;

  static const _fuelTypes = ['ガソリン', '軽油', '混合油'];

  static const _staffList = [
    '前田要人',
    '大迫秀人',
    '赤﨑隆則',
    'レーテーアイン',
    '鹿籠六昭平',
    '留盛慈文',
    '藤田光昭',
    '留盛涼子',
    '河鰭夕美子',
    '今和泉幸代',
    '南伊吹',
    '鉾之原吉嗣',
    '塚田健一',
    '長尾学',
    '留盛勝男',
    '汐満稀星',
    '塩田未成',
    '原口浩二',
    '白石孝博',
    'ホアンベトラム',
    'ダンタイントゥアン',
    '瀧尾護',
    '取違優子',
    'その他（手動入力）',
  ];

  static const _managerList = [
    '留盛慈文',
    '藤田光昭',
    '前田要人',
    '赤﨑隆則',
    '鹿籠六昭平',
    '留盛勝男',
  ];

  @override
  void initState() {
    super.initState();
    _purchasedAt = DateTime.now();
    final c = widget.prefillCustomer;
    if (c != null) {
      _nameController.text = c.name;
      _autoAddressController.text = c.address;
      _phoneController.text = c.phone;
    }
    _zipController.addListener(_onZipChanged);
  }

  void _onZipChanged() {
    final digits = _zipController.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 7 && !_fetchingAddress) {
      _fetchAddress(digits);
    }
  }

  @override
  void dispose() {
    _zipController.removeListener(_onZipChanged);
    _nameController.dispose();
    _zipController.dispose();
    _autoAddressController.dispose();
    _streetController.dispose();
    _phoneController.dispose();
    _quantityController.dispose();
    _purposeController.dispose();
    _staffOtherController.dispose();
    super.dispose();
  }

  Future<void> _fetchAddress(String zip) async {
    setState(() => _fetchingAddress = true);
    try {
      final uri = Uri.parse(
          'https://zipcloud.ibsnet.co.jp/api/search?zipcode=$zip');
      final response = await http.get(uri);
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>?;
        if (results != null && results.isNotEmpty) {
          final r = results[0] as Map<String, dynamic>;
          final addr =
              '${r['address1'] ?? ''}${r['address2'] ?? ''}${r['address3'] ?? ''}';
          setState(() => _autoAddressController.text = addr);
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('該当する住所が見つかりませんでした')),
            );
          }
        }
      }
    } catch (_) {
      // ネットワークエラーは無視
    } finally {
      if (mounted) setState(() => _fetchingAddress = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchasedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_purchasedAt),
    );
    if (!mounted) return;
    setState(() {
      _purchasedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time?.hour ?? _purchasedAt.hour,
        time?.minute ?? _purchasedAt.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final staffName = _staffName == 'その他（手動入力）'
        ? _staffOtherController.text.trim()
        : _staffName!;
    final address =
        '${_autoAddressController.text.trim()} ${_streetController.text.trim()}'
            .trim();
    final zip = _zipController.text.replaceAll(RegExp(r'[^\d]'), '');

    try {
      final customerId = await FirestoreService.createOrUpdateCustomer(
        name: _nameController.text.trim(),
        address: address,
        phone: _phoneController.text.trim(),
      );

      final recordId = await FirestoreService.createSalesRecord(
        customerId: customerId,
        customerName: _nameController.text.trim(),
        postalCode: zip,
        address: address,
        phone: _phoneController.text.trim(),
        purchasedAt: _purchasedAt,
        fuelType: _fuelType,
        quantity: double.tryParse(_quantityController.text.trim()) ?? 0.0,
        purpose: _purposeController.text.trim(),
        staffName: staffName,
        managerName: _managerName!,
      );

      if (!mounted) return;
      setState(() => _saving = false);

      final goToPrint = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('保存完了'),
          content: const Text('販売記録を保存しました。\n印刷・PDF出力画面へ進みますか？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('ホームへ戻る'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('印刷・PDF出力'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      if (goToPrint == true) {
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => RecordDetailScreen(recordId: recordId),
          ),
        );
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存中にエラーが発生しました: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy年MM月dd日  HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.prefillCustomer != null ? '再購入記録の作成' : '新規販売記録',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // 購入日時
                _SectionLabel('購入日時'),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          fmt.format(_purchasedAt),
                          style: const TextStyle(fontSize: 17),
                        ),
                        const Spacer(),
                        const Icon(Icons.edit, size: 18, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 氏名
                _SectionLabel('氏名'),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(hintText: '例：山田 太郎'),
                  style: const TextStyle(fontSize: 17),
                  validator: _required,
                ),
                const SizedBox(height: 16),

                // 郵便番号
                _SectionLabel('郵便番号'),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _zipController,
                        decoration: const InputDecoration(
                          hintText: '例：1234567（7桁で住所を自動補完）',
                        ),
                        style: const TextStyle(fontSize: 17),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[\d\-]')),
                          LengthLimitingTextInputFormatter(8),
                        ],
                      ),
                    ),
                    if (_fetchingAddress)
                      const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // 都道府県・市区町村（自動補完）
                _SectionLabel('都道府県・市区町村'),
                TextFormField(
                  controller: _autoAddressController,
                  decoration: const InputDecoration(
                    hintText: '郵便番号入力で自動補完、または直接入力',
                  ),
                  style: const TextStyle(fontSize: 17),
                ),
                const SizedBox(height: 12),

                // 番地・建物名
                _SectionLabel('番地・建物名'),
                TextFormField(
                  controller: _streetController,
                  decoration: const InputDecoration(
                    hintText: '例：1-2-3 〇〇マンション101',
                  ),
                  style: const TextStyle(fontSize: 17),
                  validator: (v) {
                    if ((v == null || v.trim().isEmpty) &&
                        _autoAddressController.text.trim().isEmpty) {
                      return '住所を入力してください';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 電話番号
                _SectionLabel('連絡先・電話番号'),
                TextFormField(
                  controller: _phoneController,
                  decoration:
                      const InputDecoration(hintText: '例：090-1234-5678'),
                  style: const TextStyle(fontSize: 17),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d\-]')),
                  ],
                  validator: _required,
                ),
                const SizedBox(height: 16),

                // 油種
                _SectionLabel('油種'),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _fuelType,
                  decoration: const InputDecoration(),
                  style:
                      const TextStyle(fontSize: 17, color: Colors.black87),
                  items: _fuelTypes
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _fuelType = v!),
                ),
                const SizedBox(height: 16),

                // 購入数量
                _SectionLabel('購入数量（L）'),
                TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    hintText: '例：10.0',
                    suffixText: 'L',
                  ),
                  style: const TextStyle(fontSize: 17),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'[\d\.]')),
                  ],
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return '数量を入力してください';
                    if (double.tryParse(v.trim()) == null) return '正しい数値を入力してください';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 購入目的
                _SectionLabel('購入目的'),
                TextFormField(
                  controller: _purposeController,
                  decoration: const InputDecoration(
                    hintText: '例：農業機械用、発電機用 など',
                  ),
                  style: const TextStyle(fontSize: 17),
                  maxLines: 2,
                  validator: _required,
                ),
                const SizedBox(height: 16),

                // 担当者名（プルダウン）
                _SectionLabel('担当者名'),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _staffName,
                  hint: const Text('担当者を選択してください'),
                  decoration: const InputDecoration(),
                  style:
                      const TextStyle(fontSize: 17, color: Colors.black87),
                  isExpanded: true,
                  items: _staffList
                      .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _staffName = v),
                  validator: (v) =>
                      v == null ? '担当者を選択してください' : null,
                ),
                if (_staffName == 'その他（手動入力）') ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _staffOtherController,
                    decoration:
                        const InputDecoration(hintText: '担当者名を入力'),
                    style: const TextStyle(fontSize: 17),
                    validator: (v) {
                      if (_staffName == 'その他（手動入力）' &&
                          (v == null || v.trim().isEmpty)) {
                        return '担当者名を入力してください';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 16),

                // 責任者（乙四資格保有者）
                _SectionLabel('責任者（乙四資格保有者）'),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _managerName,
                  hint: const Text('責任者を選択してください'),
                  decoration: const InputDecoration(),
                  style:
                      const TextStyle(fontSize: 17, color: Colors.black87),
                  isExpanded: true,
                  items: _managerList
                      .map((m) =>
                          DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => _managerName = v),
                  validator: (v) =>
                      v == null ? '責任者を選択してください' : null,
                ),
                const SizedBox(height: 32),

                // 保存ボタン
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 60),
                    textStyle: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 28,
                          width: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('保存する'),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? '必須項目です' : null;
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
        ),
      ),
    );
  }
}
