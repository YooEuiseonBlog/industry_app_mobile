import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/summary_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _summary = {
    'soCnt': 0,
    'deliCnt': 0,
    'undeliCnt': 0,
  };
  final _shortcuts = [
    {
      'icon': Icons.note_alt,
      'label': '수주',
      'onTap': () {/* TODO */},
      'color': Colors.yellow.shade700,
    },
    {
      'icon': Icons.description,
      'label': '발주',
      'onTap': () {/* TODO */},
      'color': Colors.blue.shade700,
    },
    {
      'icon': Icons.gavel,
      'label': '경매',
      'onTap': () {/* TODO */},
      'color': Colors.orange.shade700,
    },
    {
      'icon': Icons.compare_arrows,
      'label': '입고/출고',
      'onTap': () {/* TODO */},
      'color': Colors.green.shade700,
    },
    {
      'icon': Icons.inventory,
      'label': '재고',
      'onTap': () {/* TODO */},
      'color': Colors.purple.shade700,
    },
    {
      'icon': Icons.local_shipping,
      'label': '배송',
      'onTap': () {/* TODO */},
      'color': Colors.green.shade700,
    },
  ];

  final SummaryService _summaryService = SummaryService();

  @override
  void initState() {
    super.initState();
    _loadSummary(); // 화면이 뜰 때 요약 데이터 로드
  }

  Future<void> _loadSummary() async {
    try {
      _summary = await _summaryService.getIDSTSummary();
    } catch (e) {
      debugPrint('_loadSummary: $e');
    } finally {
      setState(() {});
    }
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.green,
      ),
      child: const Row(
        children: [
          // 좌측 텍스트
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '환영합니다.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '제로마켓님',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // 우측 프로필 아이콘
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white24,
            child: Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // 바로가기 섹션 위젯 메서드
  Widget _buildShortcutSection() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        // 1:1 비율로 정사각형 셀을 만들고...
        childAspectRatio: 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: _shortcuts.map((item) {
          return InkWell(
            onTap: item['onTap'] as void Function()?,
            borderRadius: BorderRadius.circular(8),
            // Column 자체가 셀 크기를 꽉 채우므로…
            child: Column(
              // 세로·가로 중앙 정렬
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  item['icon'] as IconData,
                  size: 36,
                  color: item['color'] as Color? ?? Colors.green,
                ),
                const SizedBox(height: 8),
                Text(item['label'] as String,
                    style: const TextStyle(fontSize: 14)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 주문·배송 현황 섹션 위젯 메서드
  Widget _buildOrderStatusSection() {
    final formatter = NumberFormat.decimalPattern();
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 상단 2개
            Row(
              children: [
                Expanded(
                  child: _statusItem(
                    title: '금일 주문 현황',
                    countText:
                        '${formatter.format(_summary['soCnt'] as int)} 건',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statusItem(
                    title: '금주 배송 현황',
                    countText:
                        '${formatter.format(_summary['deliCnt'] as int)} 건',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 하단 1개
            _statusItem(
              title: '미배송 현황',
              countText: '${formatter.format(_summary['undeliCnt'] as int)} 건',
            ),
          ],
        ),
      ),
    );
  }

  /// 개별 타일 위젯
  Widget _statusItem({
    required String title,
    required String countText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          countText,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 12),
            _buildShortcutSection(),
            const SizedBox(height: 12),
            _buildOrderStatusSection(),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
