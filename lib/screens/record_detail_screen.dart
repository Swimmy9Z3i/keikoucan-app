import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/sales_record.dart';
import '../services/firestore_service.dart';
import '../services/settings_service.dart';
import '../utils/print_service.dart';

const _kHostingBaseUrl = 'https://keikoucan-log.web.app';

class RecordDetailScreen extends StatefulWidget {
  final String recordId;

  const RecordDetailScreen({super.key, required this.recordId});

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  SalesRecord? _record;
  String _storeName = '';
  bool _loading = true;
  bool _printing = false;

  final _dateFmt = DateFormat('yyyy年MM月dd日  HH時mm分');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      FirestoreService.getSalesRecord(widget.recordId),
      SettingsService.getStoreName(),
    ]);
    if (mounted) {
      setState(() {
        _record = results[0] as SalesRecord?;
        _storeName = results[1] as String;
        _loading = false;
      });
    }
  }

  Future<void> _print() async {
    if (_record == null) return;
    setState(() => _printing = true);
    try {
      await PrintService.printSalesRecord(_record!, _storeName);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('印刷エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  void _copyUrl() {
    final url = '$_kHostingBaseUrl/records/${widget.recordId}';
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('URLをクリップボードにコピーしました')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('販売記録詳細'),
        actions: [
          if (!_loading && _record != null) ...[
            IconButton(
              icon: const Icon(Icons.link, color: Colors.white),
              tooltip: 'URLをコピー',
              onPressed: _copyUrl,
            ),
            TextButton.icon(
              icon: _printing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.print, color: Colors.white),
              label: const Text(
                '印刷・PDF',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: _printing ? null : _print,
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _record == null
              ? const Center(child: Text('記録が見つかりませんでした'))
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  _DetailRow(
                                    label: '購入日時',
                                    value: _dateFmt
                                        .format(_record!.purchasedAt),
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '氏　　名',
                                    value: _record!.customerName,
                                    bold: true,
                                  ),
                                  const Divider(),
                                  if (_record!.postalCode.isNotEmpty) ...[
                                    _DetailRow(
                                      label: '郵便番号',
                                      value: '〒${_record!.postalCode}',
                                    ),
                                    const Divider(),
                                  ],
                                  _DetailRow(
                                    label: '住　　所',
                                    value: _record!.address,
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '電話番号',
                                    value: _record!.phone,
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '油　　種',
                                    value: _record!.fuelType,
                                    valueColor:
                                        _fuelColor(_record!.fuelType),
                                    bold: true,
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '購入数量',
                                    value:
                                        '${_record!.quantity.toStringAsFixed(1)} L',
                                    bold: true,
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '購入目的',
                                    value: _record!.purpose,
                                  ),
                                  const Divider(),
                                  _DetailRow(
                                    label: '担当者名',
                                    value: _record!.staffName,
                                  ),
                                  if (_record!.managerName.isNotEmpty) ...[
                                    const Divider(),
                                    _DetailRow(
                                      label: '責任者名',
                                      value: _record!.managerName,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 印刷ボタン
                          ElevatedButton.icon(
                            icon: const Icon(Icons.print),
                            label: const Text('印刷・PDF出力'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 56),
                              textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _printing ? null : _print,
                          ),
                          const SizedBox(height: 12),

                          // URLコピーボタン
                          OutlinedButton.icon(
                            icon: const Icon(Icons.link),
                            label: const Text('共有URLをコピー'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 52),
                              textStyle:
                                  const TextStyle(fontSize: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: _copyUrl,
                          ),
                          const SizedBox(height: 16),

                          Text(
                            '記録ID: ${_record!.id}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black38,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Color _fuelColor(String fuelType) {
    switch (fuelType) {
      case 'ガソリン':
        return const Color(0xFFD32F2F);
      case '軽油':
        return const Color(0xFF1565C0);
      case '混合油':
        return const Color(0xFF2E7D32);
      default:
        return Colors.black87;
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
