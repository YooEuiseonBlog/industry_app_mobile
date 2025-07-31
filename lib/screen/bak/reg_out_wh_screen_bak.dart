import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/screen/outwh/out_wh_success_screen.dart';
import 'package:industry_app_mobile/service/out_wh_service.dart';
import 'package:industry_app_mobile/service/so_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class RegOutWhScreenBak extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const RegOutWhScreenBak({
    super.key,
    required this.items,
  });

  @override
  State<RegOutWhScreenBak> createState() => _RegOutWhScreenBakState();
}

class _RegOutWhScreenBakState extends State<RegOutWhScreenBak> {
  late List<Map<String, dynamic>> _items;
  final OutWhService _outWhService = OutWhService();

  bool _isLoading = false;

  /// 하나라도 outStat == '1' 인 항목이 있으면 true
  bool get _hasCompleted => _items.any((i) => (i['outStat'] as String) == '1');

  bool get _allCompleted =>
      _items.every((i) => (i['outStat'] as String) == '1');

  List<Map<String, dynamic>> get _completedItems =>
      _items.where((i) => i['outStat'] == '1').toList();

  @override
  void initState() {
    super.initState();
    _items = List.from(
      widget.items.map(
        (i) => {
          ...i,
          'qty': i['rmnQty'],
          'outWhList': <Map<String, dynamic>>[],
          'outStat': '0',
          'outStatNm': '선택',
        },
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _showBottomModalSheet({required Map<String, dynamic> item}) async {
    final outWhList = await showModalBottomSheet<List<Map<String, dynamic>>>(
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      context: context,
      builder: (_) => OutWhModal(item: item),
    );

    if (outWhList != null && outWhList.isNotEmpty) {
      setState(() {
        item['outStat'] = '1';
        item['outStatNm'] = '완료';
        item['outWhList'] = outWhList;
      });
    }
  }

  void _submitOutWhList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await _outWhService.submitOutWhList(items: _completedItems);
      setState(() {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const OutWhSuccessScreen()));
      });
    } on Exception catch (e) {
      debugPrint('_submitOutWhList error: $e');
      setState(() {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('출고 등록 중에 에러가 발생하였습니다.')));
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '출고등록'),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return _buildListTile(item);
              },
            ),
          ),
        ],
      ),
      bottomSheet: _hasCompleted
          ? BottomSheet(
              onClosing: () {},
              elevation: 8, // ← 이게 그림자를 만들어 줍니다
              backgroundColor: Colors.white,
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '완료된 출고: ${_items.where((i) => i['outStat'] == '1').length}건',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        width: 120,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: _allCompleted ? _submitOutWhList : null,
                          child: const Text('저장'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : null,
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }

  ListTile _buildListTile(Map<String, dynamic> item) {
    return ListTile(
      titleAlignment: ListTileTitleAlignment.center,
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
      leading: CachedNetworkImage(
        imageUrl: item['image1'],
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
      title: Text(
        '${item['itemNm']} '
        '(${(item['rmnQty'] as double).toInt()}${item['unitNm']})',
      ),
      subtitle: Row(
        children: [
          Text(
            '상태: ',
            style: TextStyle(
              color: item['outStat'] == '1' ? Colors.blue : null,
              fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
            ),
          ),
          Text(
            '${item['outStatNm']}',
            style: TextStyle(
              color: item['outStat'] == '1' ? Colors.blue : null,
              fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min, // ← 여기!
        children: [
          // ① 드롭다운
          DropdownButton<double?>(
            value:
                (item['qty'] as double?) != null && (item['qty'] as double) > 0
                    ? item['qty'] as double
                    : null,
            hint: const Text('선택'),
            items: [
              for (var i = 1; i <= item['rmnQty']; i++)
                DropdownMenuItem(
                  value: i.toDouble(),
                  child: Text('$i'),
                ),
            ],
            onChanged: (v) => setState(() {
              if (item['qty'] != v) {
                item['qty'] = v ?? 0.0;
                item['outStat'] = '0';
                item['outStatNm'] = '선택';
                item['outWhList'] = [];
              }
            }),
          ),
          const SizedBox(width: 8),
          // ② 버튼
          TextButton(
            onPressed: () => _showBottomModalSheet(item: item),
            child: const Text('출고'),
          ),
        ],
      ),
    );
  }
}

class OutWhModal extends StatefulWidget {
  final Map<String, dynamic> item;
  const OutWhModal({
    super.key,
    required this.item,
  });

  @override
  State<OutWhModal> createState() => _OutWhModalState();
}

class _OutWhModalState extends State<OutWhModal> {
  late Map<String, dynamic> _item;
  bool _isLoading = false;
  late List<Map<String, dynamic>> _stckList;
  final List<Map<String, dynamic>> _outWhList = [
    {
      'whCd': null,
      'stckNo': null,
      'qty': null,
    }
  ];

  /// 같은 whCd 끼리 qty를 합산한 결과 리스트
  List<Map<String, dynamic>> get _groupedWhList {
    // 1) 중간 Map<whCd, 누적 qty>
    final Map<int, int> acc = {};

    for (final wh in _outWhList) {
      final int? whCd = wh['whCd'] as int?;
      final int? stckNo = wh['stckNo'] as int?;
      final int qty = (wh['qty'] as num?)?.toInt() ?? 0;

      if (whCd != null && qty > 0) {
        acc[whCd] = (acc[whCd] ?? 0) + qty;
      }
    }

    // 2) Map 엔트리를 List<Map> 으로 변환
    return acc.entries
        .map((e) => {
              'whCd': e.key,
              'qty': e.value,
            })
        .toList();
  }

  bool get _passSave {
    final sum = _outWhList
        .where((wh) => wh['whCd'] != null && wh['qty'] != null)
        .fold(0.0, (acc, wh) => acc += wh['qty']);
    return _item['qty'] == sum;
  }

  bool get _canAdd {
    final last = _outWhList.last;
    return !_passSave && last['whCd'] != null && last['qty'] != null;
  }

  // service
  final _soService = SoService();

  @override
  void initState() {
    super.initState();
    _item = {...widget.item};
    selectStckList();
  }

  Future<void> selectStckList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final rawList = await _soService.selectStckList(itemId: _item['itemId']);
      setState(() {
        _stckList = rawList;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addOutWh() {
    setState(() {
      _outWhList.add({
        'whCd': null,
        'qty': null,
      });
    });
  }

  void _sumbitOutWh() {
    Navigator.pop<List<Map<String, dynamic>>>(context, _groupedWhList);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            color: Colors.green,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '출고 창고 선택',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Builder(builder: (context) {
                if (_isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_item['itemNm']} / ${(_item['qty'] as double).toInt()} ${_item['unitNm']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          iconSize: 30,
                          color: _canAdd ? Colors.green : Colors.grey,
                          onPressed: _canAdd ? _addOutWh : null,
                          icon: const Icon(Icons.add_box_rounded),
                        ),
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _outWhList.length,
                        itemBuilder: (context, index) {
                          final outWh = _outWhList[index];
                          return _buildDropDownMenu(outWh: outWh);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GradientButton(
                        mode: _passSave ? ButtonMode.success : ButtonMode.rest,
                        title: '저장',
                        onTap: _passSave ? _sumbitOutWh : null,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropDownMenu({required Map<String, dynamic> outWh}) {
    // 1) 선택된 창고 코드
    final int? whCd = outWh['whCd'] as int?;

    // 1) 창고별 원래 재고량
    final matchedStock = whCd == null
        ? null
        : _stckList.firstWhere(
            (s) => s['whCd'] == whCd,
            orElse: () => <String, dynamic>{'stckQty': 0},
          );

    final int stckQty = (matchedStock?['stckQty'] as num?)?.toInt() ?? 0;

    // 3) 전체 출고 가능량
    final int maxAllowed = (_item['qty'] as double).toInt();

    // 4) 최종 상한: whCd가 선택됐을 때만 재고량과 전체량 중 작은 값을 쓰고,
    //    선택 전에는 0으로 만들어 “선택 불가” 상태를 연출
    final int maxQty =
        (whCd != null && stckQty > 0) ? stckQty.clamp(1, maxAllowed) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // — 창고 선택 드롭다운
        DropdownButton<int?>(
          isExpanded: true,
          hint: const Text('창고 선택'),
          value: whCd,
          items: _stckList
              .map(
                (s) => DropdownMenuItem<int?>(
                  value: s['whCd'] as int,
                  child: Text(
                      '${s['whNm']} (재고: ${(s['stckQty'] as double).toInt()} ${_item['unitNm']})'),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() {
            outWh['whCd'] = value;
            outWh['qty'] = null; // 창고 바뀌면 수량 초기화
          }),
        ),

        const SizedBox(height: 8),

        // — 수량 선택 드롭다운
        DropdownButton<int?>(
          isExpanded: true,
          // whCd가 null이면 안내 메시지, 아니라면 기본 hint
          hint: Text(whCd == null ? '창고 먼저 선택' : '수량 선택'),
          value: (outWh['qty'] as int?) != null && whCd != null
              ? outWh['qty'] as int
              : null,
          // 선택 전이나 재고 0일 때 빈 리스트 → 드롭다운이 비활성화됨
          items: maxQty > 0
              ? List.generate(
                  maxQty,
                  (i) => DropdownMenuItem<int?>(
                    value: i + 1,
                    child: Text('${i + 1} ${_item['unitNm']}'),
                  ),
                )
              : [],
          // whCd가 선택되지 않았거나 재고 0이면 onChanged null → 비활성화
          onChanged: (maxQty > 0)
              ? (value) => setState(
                    () {
                      outWh['qty'] = value;
                    },
                  )
              : null,
        ),
      ],
    );
  }
}
