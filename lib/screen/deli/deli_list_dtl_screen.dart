import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/image/custom_cached_network_image.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:industry_app_mobile/widget/section/expandable_section.dart';

class DeliListDtlScreen extends StatelessWidget {
  final Map<String, dynamic> deliMap;
  const DeliListDtlScreen({
    super.key,
    required this.deliMap,
  });

  /// procRKey, itemId가 같은 항목들끼리 deliQty와 deliAmnt를 합쳐서 반환하는 Getter
  List<Map<String, dynamic>> get groupedItems {
    final Map<String, Map<String, dynamic>> temp = {};
    final rawItems = (deliMap['items'] as List).cast<Map<String, dynamic>>();
    for (var item in rawItems) {
      final key = '${item['procRKey']}_${item['itemId']}';
      if (temp.containsKey(key)) {
        temp[key]!['deliQty'] =
            (temp[key]!['deliQty'] as num) + (item['deliQty'] as num);
        temp[key]!['deliAmnt'] =
            (temp[key]!['deliAmnt'] as num) + (item['deliAmnt'] as num);
      } else {
        temp[key] = Map<String, dynamic>.from(item);
      }
    }
    return temp.values.toList();
  }

  Color _getStatColor(String stat) {
    return switch (stat) {
      '0' => Colors.grey, // 배송 접수
      '1' => Colors.orange, // 배송 접수 승인
      '2' => Colors.red, // 배송 중
      '3' => Colors.blue, // 배송완료
      _ => Colors.black, // 기타
    };
  }

  Color _getDivColor(String div) {
    return switch (div) {
      '0' => Colors.green, // 일반
      '1' => Colors.red, // 반품
      _ => Colors.black, // 기타
    };
  }

  @override
  Widget build(BuildContext context) {
    final items = groupedItems;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '배송 정보',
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
                    label: '업체명',
                    value: Text(
                      deliMap['partnerCom']['industNm'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송코드',
                    value: Text(
                      deliMap['deliCd'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '송장번호',
                    value: Text(
                      deliMap['invcNo'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송일자',
                    value: Text(
                      formatYyyyMMdd(deliMap['deliDate'], '-'),
                      style: const TextStyle(
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '우편번호',
                    value: deliMap['endZipCd'],
                  ),
                  InfoRow(
                    label: '주소',
                    value: deliMap['endAddr'],
                  ),
                  InfoRow(
                    label: '상세주소',
                    value: deliMap['endAddrDtl'],
                  ),
                  InfoRow(
                    label: '유형',
                    value: Text(
                      getOrHyphen(deliMap['deliDivNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getDivColor(deliMap['deliDiv']),
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(deliMap['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getStatColor(deliMap['stat']),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                initiallyExpanded: items.isNotEmpty,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _buildDeliItemCard(item: item);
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

  Widget _buildDeliItemCard({required Map<String, dynamic> item}) {
    final formattedPrice = formatCurrency(item['price'] as double? ?? 0.0);
    final formattedAmnt = formatCurrency(item['deliAmnt']);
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
                  '${item['itemNm']}(${item['deliQty'].toInt()})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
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
                imageUrl: item['image1'],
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
                          const Text('제조사'),
                          Text(
                            '${item['mnfct']}/${item['origin']}',
                            style: const TextStyle(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('단위'),
                          Text(
                            item['unitNm'],
                            style: const TextStyle(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('단가'),
                          Text(
                            '$formattedPrice원',
                            style: const TextStyle(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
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
