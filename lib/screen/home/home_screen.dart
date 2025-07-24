import 'package:flutter/material.dart';
import 'package:industry_app_mobile/constants/shorcuts.dart';
import 'package:industry_app_mobile/observer/route_observer.dart';
import 'package:industry_app_mobile/service/common_service.dart';
import 'package:industry_app_mobile/service/summary_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  Map<String, int> _summary = {
    'soCnt': 0,
    'deliCnt': 0,
    'undeliCnt': 0,
  };

  final CommonService _commonService = CommonService();
  final SummaryService _summaryService = SummaryService();

  @override
  void initState() {
    super.initState();
    _loadSummary();
    _commonService.updateAndSetCurrentUser(context);
    _commonService.updateCategories(context);
    _commonService.updateStatCodes(context);
    _commonService.updateDeliComList(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    // 뒤로 와서 화면이 다시 보여질 때마다 0으로 초기화
    _commonService.setNavIndex(context, 0);
    _loadSummary();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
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
    final user = _commonService.getCurrentUser(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.green,
      ),
      child: Row(
        children: [
          // 좌측 텍스트
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '환영합니다.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.userNm} 님',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // 우측 프로필 아이콘
          const CircleAvatar(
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
    // onTap: (BuildContext) → void 로 정의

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
        children: shortcuts.map((item) {
          final onTapWithContext =
              item['onTap'] as void Function(BuildContext)?;
          return InkWell(
            onTap: onTapWithContext != null
                ? () => onTapWithContext(context)
                : null,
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
            Row(
              children: [
                Expanded(
                  child: _statusItem(
                    title: '금일 수주 현황',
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
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
              ),
              child: Text(
                '수주',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 5),
            _buildOrderStatusSection(),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
