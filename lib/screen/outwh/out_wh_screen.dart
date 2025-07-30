import 'package:flutter/material.dart';
import 'package:industry_app_mobile/observer/route_observer.dart';
import 'package:industry_app_mobile/screen/outwh/reg_out_wh_screen.dart';
import 'package:industry_app_mobile/service/out_wh_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/so_item_card.dart';
import 'package:industry_app_mobile/widget/msg/no_data.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class OutWhScreen extends StatefulWidget {
  const OutWhScreen({super.key});

  @override
  State<OutWhScreen> createState() => _OutWhScreenState();
}

class _OutWhScreenState extends State<OutWhScreen> with RouteAware {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, dynamic>> _fixSoItems = [];
  final OutWhService _outWhService = OutWhService();
  PersistentBottomSheetController? _sheetController;
  double _sheetHeight = 0;

  List<Map<String, dynamic>> get _selectedItems =>
      _fixSoItems.where((i) => i['selected'] as bool).toList();

  @override
  void initState() {
    super.initState();
    _loadFixSoItems();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 이 State 객체를 routeObserver에 등록
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void dispose() {
    // 구독 해제
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // 화면이 다시 foreground 로 돌아왔을 때 호출
  @override
  void didPopNext() {
    super.didPopNext();
    // 자식 화면에서 pop 되어 이 화면으로 돌아올 때
    _loadFixSoItems(); // 예: 데이터 다시 읽기
    _udpateBottomSheet(); // 혹은 바텀시트 상태 갱신
  }

  Future<void> _loadFixSoItems() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      final fixSoItems = await _outWhService.selectFixSoItemList();

      setState(() {
        _fixSoItems = fixSoItems
            .map(
              (i) => {
                ...i,
                'selected': false,
              },
            )
            .toList();
      });
    } catch (e) {
      debugPrint('_loadFixSoItems ex: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('데이터를 가져오는 중에 에러가 발생했습니다.'),
          ),
        );
      }
    }
  }

  void _udpateBottomSheet() {
    final count = _selectedItems.length;
    final double targetHeight = count == 0 ? 0 : 80.0;

    setState(() => _sheetHeight = targetHeight);

    if (_sheetController == null && targetHeight > 0) {
      _sheetController = _scaffoldKey.currentState!.showBottomSheet((context) {
        return _buildAnimatedSheet();
      });

      // 시트 내부를 갱신할 때 쓸 setState 콜백
      _sheetController!.closed.then((_) {
        // 닫힐 때 컨트롤러 초기화
        _sheetController = null;
      });
    } else if (_sheetController != null) {
      if (targetHeight == 0) {
        _sheetController!.close();
      } else {
        // 이미 열려 있는 시트라면, 아래처럼 내부를 다시 그리도록 요청합니다.
        _sheetController!.setState!(() {
          // 빈 바디; setState 호출만으로 내부 빌드 트리 전체가 업데이트 됩니다.
        });
      }
    }
  }

  Widget _buildAnimatedSheet() {
    return BottomSheet(
      onClosing: () {},
      elevation: 10, // 그림자 높이
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: _sheetHeight,
          width: double.infinity,
          child: _sheetHeight == 0
              ? const SizedBox.shrink()
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: Text(
                                '출고 요청 품목: ${_selectedItems.length}건',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.green,
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        RegOutWhScreen(items: _selectedItems),
                                  ),
                                );
                              },
                              child: const Text('출고요청 등록'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: const MobileAppBar(title: '출고요청'),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        child: Builder(builder: (context) {
          if (_fixSoItems.isEmpty) return const NoData();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.only(bottom: _sheetHeight),
                  itemCount: _fixSoItems.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.7,
                  ),
                  itemBuilder: (context, index) {
                    final item = _fixSoItems[index];
                    return SoItemCard(
                      soDate: item['soDate'],
                      partnerNm: item['partnerNm'],
                      itemNm: item['itemNm'],
                      qty: item['rmnQty'],
                      unitNm: item['unitNm'],
                      origin: item['origin'],
                      mnfct: item['mnfct'],
                      image: item['image1'],
                      selected: item['selected'],
                      price: item['price'],
                      onSelected: (val) {
                        item['selected'] = val;

                        setState(() {});
                        _udpateBottomSheet();
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
