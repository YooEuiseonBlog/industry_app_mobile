import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/formatter/formatters.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/service/so_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/image/custom_cached_network_image.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:industry_app_mobile/widget/section/expandable_section.dart';
import 'package:provider/provider.dart';

class OrderReceiptDtlScreen extends StatefulWidget {
  final Map<String, dynamic> soMap;
  const OrderReceiptDtlScreen({
    super.key,
    required this.soMap,
  });

  @override
  State<OrderReceiptDtlScreen> createState() => _OrderReceiptDtlScreenState();
}

class _OrderReceiptDtlScreenState extends State<OrderReceiptDtlScreen> {
  late Map<String, dynamic> _soMap;
  late List<Map<String, dynamic>> _items;
  final SoService soService = SoService();
  bool _loading = false;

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
  void initState() {
    super.initState();
    // 위젯 파라미터를 상태 변수로 복사
    _soMap = Map<String, dynamic>.from(widget.soMap);
    _items = (_soMap['items'] as List).cast<Map<String, dynamic>>();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _confirmOrderReceipt() async {
    if (_loading) return;
    setState(() {
      _loading = true;
    });

    try {
      await soService.confirmOrderReceipt(soNo: _soMap['soNo']);
      if (mounted) {
        final soHStat =
            context.read<AppStateProvider>().state.comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '1').first;
          setState(() {
            _soMap['stat'] = stat.key;
            _soMap['statNm'] = stat.name;
          });
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
      }
    } on Exception catch (e) {
      debugPrint('_confirmOrderReceipt error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // OrderReceiptDtlScreen 안에 두는 것으로 가정
  void _showReleaseRequestModal({
    required String soNo,
    required Map<String, dynamic> item,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        // 모달을 제어하는 별도 위젯을 리턴
        return ReleaseRequestModal(soNo: soNo, item: item);
      },
    );
    if (result != null && result) {
      setState(() {
        if (mounted) {
          final statNm = context
              .read<AppStateProvider>()
              .state
              .comCodes['soDStat']!
              .where((s) => s.key == '3')
              .first;
          item['stat'] = '3';
          item['statNm'] = statNm.name;
          item['stckQty'] -= item['soQty'];
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '수주 정보',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        showSearch: false,
        showBasket: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// [배송정보 섹션]
              ExpandableSection(
                title: '정보',
                initiallyExpanded: true,
                children: [
                  InfoRow(
                    label: '수주번호',
                    value: Text(
                      getOrHyphen(_soMap['soNo']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송 요청일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_soMap['deliRqstDate'], '-'),
                    ),
                  ),
                  InfoRow(
                    label: '우편번호',
                    value: getOrHyphen(_soMap['zipCd']),
                  ),
                  InfoRow(
                    label: '주소',
                    value: getOrHyphen(_soMap['addr']),
                  ),
                  InfoRow(
                    label: '상세주소',
                    value: getOrHyphen(_soMap['addrDtl']),
                  ),
                  InfoRow(
                    label: '주문일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_soMap['poDate'], '-'),
                    ),
                  ),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(_soMap['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getColor(_soMap['stat']),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                initiallyExpanded: _items.isNotEmpty,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final soNo = _soMap['soNo'];
                      final item = _items[index];
                      return _buildItemCard(soNo: soNo, item: item);
                    },
                    separatorBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(
                        color: Colors.grey, // 구분선 색
                        thickness: 1, // 선 굵기
                        height: 1, // 선 자체가 차지하는 높이
                        indent: 12, // 좌측 여백
                        endIndent: 12, // 우측 여백
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GradientButton(
                        title: _soMap['stat'] == '0' ? '수주 확정' : '뒤로가기',
                        onTap: _loading
                            ? null
                            : _soMap['stat'] != '0'
                                ? () {
                                    Navigator.pop(context, false);
                                  }
                                : _confirmOrderReceipt,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }

  Widget _buildItemCard({
    required String soNo,
    required Map<String, dynamic> item,
  }) {
    // 1) 널 허용 캐스트 후 기본값 채우기
    final unitNm = item['unitNm'];
    final soQty = (item['soQty'] as num?)?.toInt() ?? 0;
    final stckQty = (item['stckQty'] as num?)?.toInt() ?? 0;
    final priceValue = (item['price'] as num?)?.toDouble() ?? 0.0;
    final amntValue = (item['amnt'] as num?)?.toDouble() ?? 0.0;
    final formattedPrice = formatCurrency(priceValue);
    final formattedAmnt = formatCurrency(amntValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ────────────────────────────────────────────────────────
          // 헤더: 품목명, 수량, 상태
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${item['itemNm']}${unitNm != null ? '($unitNm)' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  ' | ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${item['statNm']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ────────────────────────────────────────────────────────
          // 이미지 + 세부 정보
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCachedNetworkImage(
                width: 100,
                height: 100,
                fit: BoxFit.fill,
                imageUrl: item['image1'],
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 단가
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('단가'),
                          Text(
                            '$formattedPrice원',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('수량'),
                          Text(
                            '$soQty개',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // 재고
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('재고'),
                          Text(
                            '$stckQty개',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // 재고
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('금액'),
                          Text(
                            '$formattedAmnt원',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ────────────────────────────────────────────────────────
          // 수주확정 상태에서만 출고 요청 버튼 보여주기
          if (_soMap['stat'] == '1' &&
              item['stat'] == '0' &&
              soQty <= stckQty) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0CC277),
                  minimumSize: const Size.fromHeight(40),
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  elevation: 0,
                ),
                onPressed: () => _showReleaseRequestModal(
                  soNo: soNo,
                  item: item,
                ),
                child: const Text('출고 요청'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────
/// 모달 콘텐츠 전용 위젯
/// ─────────────────────────────────────────────────────────────
class ReleaseRequestModal extends StatefulWidget {
  final String soNo;
  final Map<String, dynamic> item;
  const ReleaseRequestModal({
    super.key,
    required this.soNo,
    required this.item,
  });

  @override
  State<ReleaseRequestModal> createState() => _ReleaseRequestModalState();
}

class _ReleaseRequestModalState extends State<ReleaseRequestModal> {
  static const flatGreen = Color(0xFF00B14F);
  final SoService _soService = SoService();
  final List<int> entries = [0];
  bool _isLoading = false;
  List<Map<String, dynamic>> _stckList = [
    {
      'stckNo': null,
      'whCd': null,
      'whNm': '선택',
      'itemId': null,
      'stckQty': 0.0,
    },
  ];

  // 각 행별 선택된 재고번호
  final List<int?> selectedStckNos = [null];

  // 각 행별 수량 컨트롤러
  final List<TextEditingController> qtyControllers = [TextEditingController()];

  @override
  void initState() {
    super.initState();
    _loadStckList();
  }

  @override
  void dispose() {
    for (var c in qtyControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadStckList() async {
    var raw = await _soService.selectStckList(itemId: widget.item['itemId']);

    setState(() {
      _stckList = [
        {
          'stckNo': null,
          'whCd': null,
          'whNm': '선택',
          'itemId': widget.item['itemId'],
          'stckQty': 0.0
        },
        ...raw
      ];
    });
  }

  /// 현재 입력된 수량들의 합
  double get _currentTotal => qtyControllers
      .map((c) => double.tryParse(c.text) ?? 0)
      .fold(0.0, (a, b) => a + b);

  // 각 행별 최대 재고
  double _maxForRow(int idx) {
    final stckNo = selectedStckNos[idx];
    if (stckNo == null) return 0.0;
    return (_stckList.firstWhere((e) => e['stckNo'] == stckNo)['stckQty']
            as num)
        .toDouble();
  }

  /// 추가 버튼 활성 여부:
  /// 1) 모든 행에 창고 선택 & 수량 입력 완료
  /// 2) 합계가 soQty 미만
  bool get _canAdd {
    final soQty = widget.item['soQty'] as double? ?? 0.0;
    // 모든 행에 stckNo 선택 & qty 입력, 총합 < soQty
    for (var i = 0; i < entries.length; i++) {
      if (selectedStckNos[i] == null || qtyControllers[i].text.isEmpty) {
        return false;
      }
    }
    return _currentTotal < soQty;
  }

  /// 최종 제출 가능 여부 (기존 로직)
  bool get isValid {
    final soQty = widget.item['soQty'] as double? ?? 0.0;
    if (_currentTotal != soQty) return false;
    for (var i = 0; i < entries.length; i++) {
      final entered = double.tryParse(qtyControllers[i].text) ?? 0;
      if (entered <= 0 || entered > _maxForRow(i)) return false;
    }
    return true;
  }

  Future<void> _submitRegOutWh() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    // 1) 같은 stckNo끼리 합산할 Map 생성
    final soQty = widget.item['soQty'] as double? ?? 0.0;
    final Map<int, double> grouped = {};

    for (var i = 0; i < entries.length; i++) {
      final stckNo = selectedStckNos[i];
      final qty = double.tryParse(qtyControllers[i].text) ?? 0.0;
      if (stckNo == null || qty <= 0) continue;

      final prev = grouped[stckNo] ?? 0.0;
      final sum = prev + qty;

      // soQty를 넘지 않도록 cap
      grouped[stckNo] = sum > soQty ? soQty : sum;
    }

    // 2) Map을 List<Map<String, dynamic>> 형태로 반환
    final payload = grouped.entries
        .map((e) => <String, dynamic>{
              'stckNo': e.key,
              'qty': e.value,
            })
        .toList();

    try {
      await _soService.registerOutWh(
        soNo: widget.soNo,
        soSeq: widget.item['soSeq'] as int,
        itemId: widget.item['itemId'] as int,
        stocks: payload,
      );
      debugPrint('✅ 서버 응답 성공');
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('출고 요청이 정상 처리되었습니다.')),
        );
      }
    } on Exception catch (e) {
      debugPrint('_submitReleaseRequest error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('출고 요청에 실패했습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.8;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(screenHeight * 0.4, 300),
          maxHeight: maxHeight,
        ),
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              // 헤더
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                height: 56,
                color: flatGreen,
                child: Row(
                  children: [
                    const Text(
                      '출고 요청',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 상단 라벨 + 추가
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '품목명: ${widget.item['itemNm']}  /  수주량: ${((widget.item['soQty'] as num?) ?? 0.0).toInt()}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // 추가 버튼: 활성/비활성 처리
                    TextButton.icon(
                      onPressed: _canAdd
                          ? () {
                              setState(() {
                                entries.add(entries.length);
                                selectedStckNos.add(null);
                                qtyControllers.add(TextEditingController());
                              });
                            }
                          : null,
                      icon: Icon(
                        Icons.add,
                        color: _canAdd ? flatGreen : Colors.grey,
                      ),
                      label: Text(
                        '추가',
                        style: TextStyle(
                          color: _canAdd ? flatGreen : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // 스크롤 영역
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final maxStock = _maxForRow(idx);
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 드롭다운
                          DropdownButtonFormField<int?>(
                            decoration: const InputDecoration(
                              labelText: '창고 선택',
                              border: UnderlineInputBorder(),
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 12),
                            ),
                            isExpanded: true,
                            items: _stckList.map((st) {
                              final stckNo = st['stckNo'] as int?;
                              final whNm = st['whNm'] as String?;
                              final unitNm = st['unitNm'] as String? ?? '-';
                              final qty = (st['stckQty'] as num).toInt();
                              final prodDate = st['prodDate'] != null
                                  ? formatYyyyMMdd(st['prodDate'], '-')
                                  : '';
                              final expDate = st['expDate'] != null
                                  ? formatYyyyMMdd(st['expDate'], '-')
                                  : '';

                              final label = stckNo != null
                                  ? '$whNm / $qty / $unitNm / $prodDate ~ $expDate'
                                  : '선택';

                              return DropdownMenuItem<int?>(
                                value: stckNo,
                                child: Text(label),
                              );
                            }).toList(),
                            value: selectedStckNos[idx],
                            onChanged: (val) {
                              setState(() {
                                selectedStckNos[idx] = val;
                                qtyControllers[idx].text = val != null
                                    ? (widget.item['soQty'] as num? ?? 0.0)
                                        .toInt()
                                        .toString()
                                    : '';
                              });
                            },
                          ),

                          const SizedBox(height: 12),

                          // 출고 수량 입력: 선택된 창고 있을 때만 활성화
                          TextField(
                            controller: qtyControllers[idx],
                            enabled: selectedStckNos[idx] != null,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly, // 숫자만
                              ThousandsFormatter(), // 천 단위 콤마
                            ],
                            onChanged: (val) {
                              final parsed = double.tryParse(val) ?? 0;
                              // 재고량과 수주량 중 작은 값을 한도로 설정
                              final limit = min(
                                maxStock,
                                widget.item['soQty'] as double? ?? 0.0,
                              );
                              if (parsed > limit) {
                                final capped = limit.toInt().toString();
                                qtyControllers[idx].text = capped;
                                // 커서 위치를 텍스트 끝으로
                                qtyControllers[idx].selection =
                                    TextSelection.fromPosition(
                                  TextPosition(offset: capped.length),
                                );
                              }
                              setState(() {});
                            },
                            decoration: const InputDecoration(
                              hintText: '출고 수량',
                              border: UnderlineInputBorder(),
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 12),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 바텀 버튼
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: isValid ? _submitRegOutWh : null,
                    style: TextButton.styleFrom(
                      backgroundColor: isValid ? flatGreen : Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '출고 등록',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
