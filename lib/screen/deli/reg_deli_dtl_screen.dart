import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/screen/deli/deli_success_screen.dart';
import 'package:industry_app_mobile/service/deli_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/check_item_v3.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class RegDeliDtlScreen extends StatefulWidget {
  final Map<String, dynamic> deliHMap;
  const RegDeliDtlScreen({
    super.key,
    required this.deliHMap,
  });

  @override
  State<RegDeliDtlScreen> createState() => _RegDeliDtlScreenState();
}

class _RegDeliDtlScreenState extends State<RegDeliDtlScreen> {
  List<Map<String, dynamic>> _outWhList = [];
  final DeliService _deliService = DeliService();
  bool get _hasSelection => _outWhList.any((item) => item['selected'] as bool);
  List<Map<String, dynamic>> get _selectedItems =>
      _outWhList.where((owh) => owh['selected'] as bool).toList();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOutWhList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadOutWhList() async {
    final rawOutWhList = await _deliService.selectOutWhList(
      partnerCd: widget.deliHMap['partnerCd'],
    );

    setState(() {
      _outWhList = rawOutWhList.map((e) => {...e, 'selected': false}).toList();
    });
  }

  Future<void> _saveDeliData() async {
    try {
      if (_isLoading) return;
      setState(() {
        _isLoading = true;
      });

      if (_selectedItems.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('배송할 출고품목을 선택해주세요.')));
      } else {
        await _deliService.insertDeli(
          deliHMap: widget.deliHMap,
          items: _selectedItems,
        );
        setState(() {
          _outWhList.removeWhere((item) => item['selected'] as bool);
          Navigator.pop(context);
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const DeliSuccessScreen()));
        });
      }
    } on DioException catch (e) {
      debugPrint('_saveDeliData ex: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('배송 등록 중 에러가 발생하였습니다.')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearSelection() {
    for (var item in _outWhList) {
      item['selected'] = false;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '출고 품목 등록',
        showNotification: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Spacer(),
                InkWell(
                  onTap: _clearSelection,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 5,
                    ),
                    child: Icon(
                      Icons.refresh,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.only(
                  bottom: _hasSelection ? 80 : 0, // bottomSheet 높이만큼 패딩
                ),
                itemCount: _outWhList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2열
                  crossAxisSpacing: 8, // 열 간격
                  mainAxisSpacing: 8, // 행 간격
                  childAspectRatio: 0.80, // 너비/높이 비율
                ),
                itemBuilder: (context, index) {
                  final item = _outWhList[index];
                  return CheckOutItemCard(
                    isSelected: item['selected'],
                    itemNm: item['itemNm'],
                    unitNm: item['unitNm'],
                    whNm: item['whNm'],
                    outDate: formatYyyyMMdd(item['outDate'], '-'),
                    outQty: (item['outQty'] as num?)?.toInt() ?? 0,
                    imageUrl: item['image1'],
                    onSelected: (value) {
                      setState(() {
                        item['selected'] = value;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }

  Widget _buildBottomSheet() {
    final selectedCount =
        _outWhList.where((item) => item['selected'] as bool).length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeIn,
      height: _hasSelection ? 80 : 0,
      child: _hasSelection
          ? Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    '$selectedCount개 선택',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _saveDeliData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0CC277),
                      minimumSize: const Size(100, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '배송 등록',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
