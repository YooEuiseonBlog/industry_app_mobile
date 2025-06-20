import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/service/so_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/image/custom_cached_network_image.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:industry_app_mobile/widget/section/expandable_section.dart';
import 'package:provider/provider.dart';

class OrderReceiptDtlScreen extends StatefulWidget {
  final Map<String, dynamic> soInfo;
  const OrderReceiptDtlScreen({
    super.key,
    required this.soInfo,
  });

  @override
  State<OrderReceiptDtlScreen> createState() => _OrderReceiptDtlScreenState();
}

class _OrderReceiptDtlScreenState extends State<OrderReceiptDtlScreen> {
  late Map<String, dynamic> _soInfo;
  late List<Map<String, dynamic>> _details;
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
    _soInfo = Map<String, dynamic>.from(widget.soInfo);
    _details = List<Map<String, dynamic>>.from(_soInfo['details'] as List);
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
      await soService.confirmOrderReceipt(soNo: _soInfo['soNo']);
      if (mounted) {
        final soHStat =
            context.read<AppStateProvider>().state.comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '1').first;
          setState(() {
            _soInfo['stat'] = stat.key;
            _soInfo['statNm'] = stat.name;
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
                      getOrHyphen(_soInfo['soNo']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송 요청일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_soInfo['deliRqstDate'], '-'),
                    ),
                  ),
                  InfoRow(
                    label: '우편번호',
                    value: getOrHyphen(_soInfo['zipCd']),
                  ),
                  InfoRow(
                    label: '주소',
                    value: getOrHyphen(_soInfo['addr']),
                  ),
                  InfoRow(
                    label: '상세주소',
                    value: getOrHyphen(_soInfo['addrDtl']),
                  ),
                  InfoRow(
                    label: '주문일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_soInfo['poDate'], '-'),
                    ),
                  ),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(_soInfo['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getColor(_soInfo['stat']),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                initiallyExpanded: _details.isNotEmpty,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _details.length,
                    itemBuilder: (context, index) {
                      final detail = _details[index];
                      return _buildItemCard(detail: detail);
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
                        title: _soInfo['stat'] == '0' ? '수주 확정' : '뒤로가기',
                        onTap: _loading
                            ? null
                            : _soInfo['stat'] != '0'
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

  Widget _buildItemCard({required Map<String, dynamic> detail}) {
    final formattedAmnt = formatCurrency(detail['amnt'] as double? ?? 0.0);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${detail['itemNm']} (${detail['poQty'].toInt()}/${detail['deliQty'].toInt()})',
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
                  '${detail['statNm']}',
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCachedNetworkImage(
                width: 100,
                height: 100,
                fit: BoxFit.fill,
                imageUrl: detail['image1'],
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('금액'),
                          Text(
                            '$formattedAmnt원',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            ('배송상태'),
                          ),
                          Text(
                            '${detail['deliStatNm']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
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
        ],
      ),
    );
  }
}
