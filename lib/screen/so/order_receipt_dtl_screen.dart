import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/image/custom_cached_network_image.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:industry_app_mobile/widget/section/expandable_section.dart';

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
    final details = widget.soInfo['details'] as List<Map<String, dynamic>>;
    return Scaffold(
      // 상단 AppBar
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '주문 상세',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        showSearch: false,
        showBasket: false,
      ),
      // 내용 영역
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// [배송정보 섹션]
              ExpandableSection(
                title: '주문정보',
                initiallyExpanded: true,
                children: [
                  InfoRow(label: '주문번호', value: widget.soInfo['poNo']),
                  InfoRow(label: '메모', value: widget.soInfo['deliMemo']),
                  InfoRow(
                    label: '배송 요청일',
                    value: formatYyyyMMdd(widget.soInfo['deliRqstDate'], '.'),
                  ),
                  InfoRow(
                    label: '주소',
                    value:
                        '${(widget.soInfo['zipCd'] as String? ?? '').isNotEmpty ? '[${widget.soInfo['zipCd']}]' : ''} ${widget.soInfo['addr']}',
                  ),
                  InfoRow(
                    label: '상세주소',
                    value: widget.soInfo['addrDtl'] as String? ?? '',
                  ),
                  InfoRow(label: '연락처', value: widget.soInfo['recUserPhone']),
                  InfoRow(label: '주문일', value: widget.soInfo['poDate']),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      widget.soInfo['statNm'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getColor(widget.soInfo['stat']),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                initiallyExpanded: true,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: details.length,
                    itemBuilder: (context, index) {
                      final detail = details[index];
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
                          title: '뒤로가기',
                          onTap: () {
                            Navigator.pop(context);
                          }),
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
          Text(
            detail['itemNm'],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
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
                          const Text('가격'),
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
                            ("수량"),
                          ),
                          Text(
                            '${detail['qty'].toInt()}개',
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            ("단위"),
                          ),
                          Text(
                            detail['unitNm'],
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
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
