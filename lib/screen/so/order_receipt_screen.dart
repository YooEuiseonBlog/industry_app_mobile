import 'package:flutter/material.dart';
import 'package:industry_app_mobile/screen/so/order_receipt_dtl_screen.dart';
import 'package:industry_app_mobile/service/so_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/so_card.dart';
import 'package:industry_app_mobile/widget/filterbar/date_filter_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class OrderReceiptScreen extends StatefulWidget {
  const OrderReceiptScreen({super.key});

  @override
  State<OrderReceiptScreen> createState() => _OrderReceiptScreenState();
}

class _OrderReceiptScreenState extends State<OrderReceiptScreen> {
  List<Map<String, dynamic>> _soList = [];
  final SoService _soService = SoService();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadSoList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSoList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _soList = await _soService.getSoList(soDate: _selectedDate);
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
      '1' => Colors.blue, // 수주확정
      '2' => Colors.orange, // 주문취소
      '3' => Colors.red, // 주문거절
      _ => Colors.black, // 그 외
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '수주 관리',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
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
                _loadSoList();
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                itemCount: _soList.length,
                itemBuilder: (context, index) {
                  final soMap = _soList[index];
                  final items = (soMap['items'] as List<dynamic>)
                      .cast<Map<String, dynamic>>();

                  final soAmnt = items.fold(
                    0.0,
                    (acc, curr) {
                      final amnt = curr['amnt'] != null
                          ? curr['amnt'] as double
                          : (curr['price'] as double) *
                              (curr['soQty'] as double);
                      return acc += amnt;
                    },
                  );
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: SoCard(
                      partnerNm: soMap['partnerNm'],
                      statNm1: soMap['statNm'],
                      no: soMap['soNo'],
                      date1: soMap['soDate'],
                      date2: soMap['deliRqstDate'],
                      amount: soAmnt,
                      statColor: _getColor(soMap['stat']),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderReceiptDtlScreen(soMap: soMap),
                          ),
                        );
                        await _loadSoList();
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
