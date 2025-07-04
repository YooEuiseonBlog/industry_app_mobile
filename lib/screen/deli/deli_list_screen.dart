import 'package:flutter/material.dart';
import 'package:industry_app_mobile/observer/route_observer.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/screen/deli/deli_list_dtl_screen.dart';
import 'package:industry_app_mobile/screen/deli/reg_deli_screen.dart.dart';
import 'package:industry_app_mobile/service/deli_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/deli_card.dart';
import 'package:industry_app_mobile/widget/filterbar/date_filter_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:provider/provider.dart';

class DeliListScreen extends StatefulWidget {
  const DeliListScreen({super.key});

  @override
  State<DeliListScreen> createState() => _DeliListScreenState();
}

class _DeliListScreenState extends State<DeliListScreen> with RouteAware {
  List<Map<String, dynamic>> _deliList = [];
  final DeliService _deliService = DeliService();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadDeliList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      // PageRoute 이어야 구독 가능
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    _loadDeliList();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadDeliList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _deliList = await _deliService.selectDeliList(deliDate: _selectedDate);
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('배송 데이터를 가져오는 중에 에러가 발생했습니다.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AppStateProvider>().state.navIndex != 3) {
        context.read<AppStateProvider>().setNavIndex(3);
      }
    });

    return Scaffold(
      appBar: const MobileAppBar(
        title: '배송 관리',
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
                      _loadDeliList();
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RegDeliScreen(),
                          settings: const RouteSettings(name: 'regDeli')),
                    );
                  },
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
                itemCount: _deliList.length,
                itemBuilder: (context, index) {
                  final deliMap = _deliList[index];
                  final items = (deliMap['items'] as List<dynamic>)
                      .cast<Map<String, dynamic>>();
                  final amnt =
                      items.fold(0.0, (prev, curr) => prev + curr['deliAmnt']);
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    child: DeliCard(
                      invcNo: deliMap['invcNo'] as String? ?? '-',
                      stat: deliMap['stat'],
                      statNm: deliMap['statNm'],
                      deliDiv: deliMap['deliDiv'],
                      deliDivNm: deliMap['deliDivNm'] as String? ?? '-',
                      partnerNm: deliMap['partnerCom']['industNm'],
                      deliDate: deliMap['deliDate'],
                      amount: amnt,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DeliListDtlScreen(deliMap: deliMap),
                          ),
                        );
                        await _loadDeliList();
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
