import 'package:flutter/material.dart';
import '../main.dart' show firebaseInitialized;
import '../services/firestore_service.dart';
import 'new_sale_screen.dart';
import 'customer_search_screen.dart';
import 'records_list_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _todayCount = 0;
  double _todayQuantity = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // Firebase初期化済みの場合のみデータ取得
    if (firebaseInitialized) {
      _loadTodayStats();
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadTodayStats() async {
    setState(() => _loading = true);
    final stats = await FirestoreService.getTodayStats();
    if (mounted) {
      setState(() {
        _todayCount = stats['count'] as int;
        _todayQuantity = (stats['totalQuantity'] as num).toDouble();
        _loading = false;
      });
    }
  }

  Widget _menuButton({
    required String label,
    required IconData icon,
    required Color color,
    required double height,
    required double fontSize,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ElevatedButton.icon(
        icon: Icon(icon, size: fontSize + 4),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, height),
          textStyle: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
        ),
        onPressed: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('携行缶販売記録'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '設定',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTodayStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Firebase未初期化時の警告バナー
                  if (!firebaseInitialized)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade400),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.orange.shade800),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Firebase未接続: flutterfire configure を実行してください',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 本日の統計カード
                  Card(
                    color: Colors.teal.shade50,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 24),
                      child: _loading
                          ? const Center(child: CircularProgressIndicator())
                          : Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                              children: [
                                _StatItem(
                                  label: '本日の販売件数',
                                  value: '$_todayCount 件',
                                ),
                                Container(
                                  width: 1,
                                  height: 48,
                                  color: Colors.teal.shade200,
                                ),
                                _StatItem(
                                  label: '本日の販売数量',
                                  value:
                                      '${_todayQuantity.toStringAsFixed(1)} L',
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 新規販売記録ボタン（最も目立つ）
                  _menuButton(
                    label: '新規販売記録',
                    icon: Icons.add_circle_outline,
                    color: Colors.teal,
                    height: 76,
                    fontSize: 22,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NewSaleScreen(),
                        ),
                      );
                      _loadTodayStats();
                    },
                  ),

                  // 顧客検索・再購入ボタン
                  _menuButton(
                    label: '顧客検索・再購入',
                    icon: Icons.person_search,
                    color: Colors.teal.shade400,
                    height: 62,
                    fontSize: 18,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerSearchScreen(),
                        ),
                      );
                      _loadTodayStats();
                    },
                  ),

                  // 記録一覧ボタン
                  _menuButton(
                    label: '記録一覧',
                    icon: Icons.list_alt,
                    color: Colors.teal.shade300,
                    height: 62,
                    fontSize: 18,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RecordsListScreen(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      '下に引いて更新',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ],
    );
  }
}
