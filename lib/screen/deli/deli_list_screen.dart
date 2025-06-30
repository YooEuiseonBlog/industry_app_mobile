import 'package:flutter/material.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/screen/po/order_list_dtl_screen.dart';
import 'package:industry_app_mobile/service/po_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/po_card.dart';
import 'package:industry_app_mobile/widget/filterbar/date_filter_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:provider/provider.dart';

class DeliListScreen extends StatefulWidget {
  const DeliListScreen({super.key});

  @override
  State<DeliListScreen> createState() => _DeliListScreenState();
}

class _DeliListScreenState extends State<DeliListScreen> {
  List<Map<String, dynamic>> _poList = [];
  final PoService _poService = PoService();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadPoList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadPoList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _poList = await _poService.getPoList(poDate: _selectedDate);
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
    if (context.read<AppStateProvider>().state.navIndex != 3) {
      context.read<AppStateProvider>().setNavIndex(3);
    }

    return Scaffold(
      appBar: const MobileAppBar(
        title: '배송관리',
        showBasket: false,
        showSearch: false,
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
            Row(
              children: [
                Expanded(
                  child: DateFilterBar(
                    initialDate: _selectedDate,
                    onDateChanged: (date) {
                      _selectedDate = date;
                      _loadPoList();
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.add,
                    size: 30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                itemCount: _poList.length,
                itemBuilder: (context, index) {
                  final poMap = _poList[index];
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: PoCard(
                      partnerNm: poMap['partnerNm'],
                      statNm1: poMap['statNm'],
                      no: poMap['poNo'],
                      date1: poMap['poDate'],
                      date2: poMap['deliRqstDate'],
                      amount: poMap['amnt'] ?? 0.0,
                      statColor: _getColor(poMap['stat']),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderListDtlScreen(poMap: poMap),
                          ),
                        );
                        await _loadPoList();
                      },
                    ),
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
