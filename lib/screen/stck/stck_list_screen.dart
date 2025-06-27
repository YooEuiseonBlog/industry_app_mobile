import 'package:flutter/material.dart';
import 'package:industry_app_mobile/screen/stck/stck_list_dtl_screen.dart';
import 'package:industry_app_mobile/service/stck_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/stck_card.dart';
import 'package:industry_app_mobile/widget/card/stck_item_card.dart';
import 'package:industry_app_mobile/widget/filterbar/date_filter_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class StckListScreen extends StatefulWidget {
  const StckListScreen({super.key});

  @override
  State<StckListScreen> createState() => _StckListScreenState();
}

class _StckListScreenState extends State<StckListScreen> {
  List<Map<String, dynamic>> _stckList = [];
  final StckService _stckService = StckService();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadStckList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadStckList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _stckList = await _stckService.getStckTotalList();
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('수주 데이터를 가져오는 중에 에러가 발생했습니다.'),
          ),
        );
      }
    }
  }

  // so_h_stat (공통코드)
  /// 0: 접수, 1: 수주확정, 2: 주문취소, 3: 주문거절
  Color _getColor(String stat) {
    return switch (stat) {
      '0' => Colors.grey, // 접수
      '1' => Colors.orange, // 발주 취소
      '2' => Colors.red, // 벌주 거절
      '3' => Colors.blue, // 부분 입고
      '4' => Colors.green,
      _ => Colors.black, // 기타
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: '재고관리',
        showBasket: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 상단 단일 날짜 필터 바 ───────────────────
            DateFilterBar(
              initialDate: _selectedDate,
              onDateChanged: (date) {
                _selectedDate = date;
                _loadStckList();
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 8,
                ),
                itemCount: _stckList.length,
                itemBuilder: (context, index) {
                  final stckMap = _stckList[index];
                  return StckItemCard(
                    itemNm: stckMap['itemNm'],
                    image: stckMap['image1'],
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StckListDtlScreen(poMap: stckMap),
                        ),
                      );
                      await _loadStckList();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
