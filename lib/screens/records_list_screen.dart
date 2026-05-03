import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sales_record.dart';
import '../services/firestore_service.dart';
import '../services/settings_service.dart';
import '../utils/print_service.dart';
import 'record_detail_screen.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});

  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  final _nameFilterController = TextEditingController();
  List<SalesRecord> _records = [];
  bool _loading = true;
  bool _printing = false;
  DateTime? _startDate;
  DateTime? _endDate;
  String _storeName = '';

  final _dateFmt = DateFormat('yyyy/MM/dd HH:mm');
  final _shortDateFmt = DateFormat('yyyy/MM/dd');

  @override
  void initState() {
    super.initState();
    _loadStoreName();
    _load();
  }

  @override
  void dispose() {
    _nameFilterController.dispose();
    super.dispose();
  }

  Future<void> _loadStoreName() async {
    final name = await SettingsService.getStoreName();
    if (mounted) setState(() => _storeName = name);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final records = await FirestoreService.getSalesRecords(
      startDate: _startDate,
      endDate: _endDate,
      nameFilter: _nameFilterController.text.trim().isEmpty
          ? null
          : _nameFilterController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _records = records;
        _loading = false;
      });
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
      locale: const Locale('ja'),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _load();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
    _load();
  }

  Future<void> _printAll() async {
    if (_records.isEmpty) return;
    setState(() => _printing = true);
    try {
      await PrintService.printMultipleSalesRecords(_records, _storeName);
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

  Color _fuelColor(String fuelType) {
    switch (fuelType) {
      case 'ガソリン':
        return const Color(0xFFD32F2F);
      case '軽油':
        return const Color(0xFF1565C0);
      case '混合油':
        return const Color(0xFF2E7D32);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('記録一覧'),
        actions: [
          if (!_loading && _records.isNotEmpty)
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
                'まとめて印刷',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: _printing ? null : _printAll,
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              // フィルターバー
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Column(
                  children: [
                    // 日付範囲フィルター
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _startDate == null
                                  ? '期間を選択'
                                  : '${_shortDateFmt.format(_startDate!)} 〜 ${_shortDateFmt.format(_endDate!)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            onPressed: _pickDateRange,
                          ),
                        ),
                        if (_startDate != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            tooltip: '期間フィルタ解除',
                            onPressed: _clearDateFilter,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    // 氏名検索
                    TextField(
                      controller: _nameFilterController,
                      decoration: InputDecoration(
                        hintText: '氏名で絞り込み',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _nameFilterController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _nameFilterController.clear();
                                  _load();
                                  setState(() {});
                                },
                              )
                            : null,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                      ),
                      style: const TextStyle(fontSize: 15),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _load(),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _load,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 42),
                          textStyle: const TextStyle(fontSize: 15),
                        ),
                        child: const Text('絞り込み'),
                      ),
                    ),
                  ],
                ),
              ),

              // 件数表示
              if (!_loading)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '${_records.length} 件',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 1),

              // リスト
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _records.isEmpty
                        ? const Center(
                            child: Text(
                              '記録がありません',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              itemCount: _records.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final r = _records[index];
                                return ListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                  leading: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _fuelColor(r.fuelType)
                                          .withValues(alpha: 0.12),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _fuelColor(r.fuelType),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      r.fuelType,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _fuelColor(r.fuelType),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    r.customerName,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${_dateFmt.format(r.purchasedAt)}　${r.quantity.toStringAsFixed(1)} L',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RecordDetailScreen(
                                        recordId: r.id,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
