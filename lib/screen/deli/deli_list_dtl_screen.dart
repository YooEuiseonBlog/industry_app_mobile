import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/button/gradient_button.dart';
import 'package:industry_app_mobile/widget/image/custom_cached_network_image.dart';
import 'package:industry_app_mobile/widget/input/custom_text_field.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:industry_app_mobile/widget/section/expandable_section.dart';

class DeliListDtlScreen extends StatefulWidget {
  final Map<String, dynamic> deliMap;
  const DeliListDtlScreen({
    super.key,
    required this.deliMap,
  });

  @override
  State<DeliListDtlScreen> createState() => _DeliListDtlScreenState();
}

class _DeliListDtlScreenState extends State<DeliListDtlScreen> {
  final TextEditingController _rtnQtyCtrl = TextEditingController();

  /// procRKey, itemId가 같은 항목들끼리 deliQty와 deliAmnt를 합쳐서 반환하는 Getter
  List<Map<String, dynamic>> get groupedItems {
    final Map<String, Map<String, dynamic>> temp = {};
    final rawItems =
        (widget.deliMap['items'] as List).cast<Map<String, dynamic>>();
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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _rtnQtyCtrl.dispose();
    super.dispose();
  }

  Map<String, String> parseKey(String key) {
    final parts = key.split('-');
    final procRKey = parts[0];
    final itemId = parts[1];
    return {'procRKey': procRKey, 'itemId': itemId};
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

  Future<double?> _showSetRtnQtyBottomSheet({
    required BuildContext context,
    required Map<String, dynamic> item,
  }) async {
    final double maxQty = item['deliQty'] as double? ?? 0.0;
    _rtnQtyCtrl.text = maxQty.toInt().toString();
    return showModalBottomSheet<double>(
      isScrollControlled: true,
      clipBehavior: Clip.antiAlias,
      context: context,
      builder: (context) {
        final height = MediaQuery.of(context).size.height * 0.6;

        return StatefulBuilder(builder: (
          context,
          setState,
        ) {
          bool enabled = _rtnQtyCtrl.text.trim().isNotEmpty &&
              double.tryParse(_rtnQtyCtrl.text.trim())! > 0 &&
              (double.tryParse(_rtnQtyCtrl.text.trim()))! <= maxQty;

          return SizedBox(
            height: height,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: Colors.green,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '반품 수량',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.close,
                          size: 25,
                          color: Colors.white,
                        ),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: _rtnQtyCtrl,
                        hintText: '반품수량',
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        keyboardType: TextInputType.number,
                        onChanged: (val) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '최대 ${maxQty.toInt()}개 까지 입력할 수 있습니다.',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.green,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: enabled
                        ? () => Navigator.pop<double>(
                            context, double.tryParse(_rtnQtyCtrl.text.trim()))
                        : null,
                    child: const Text('저장'),
                  ),
                )
              ],
            ),
          );
        });
      },
    );
  }

  void _submitRtn({required Map<String, dynamic> item}) async {
    final rtnQty =
        await _showSetRtnQtyBottomSheet(context: context, item: item);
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
                      widget.deliMap['partnerCom']['industNm'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송코드',
                    value: Text(
                      widget.deliMap['deliCd'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '송장번호',
                    value: Text(
                      widget.deliMap['invcNo'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송일자',
                    value: Text(
                      formatYyyyMMdd(widget.deliMap['deliDate'], '-'),
                      style: const TextStyle(
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '우편번호',
                    value: widget.deliMap['endZipCd'],
                  ),
                  InfoRow(
                    label: '주소',
                    value: widget.deliMap['endAddr'],
                  ),
                  InfoRow(
                    label: '상세주소',
                    value: widget.deliMap['endAddrDtl'],
                  ),
                  InfoRow(
                    label: '유형',
                    value: Text(
                      getOrHyphen(widget.deliMap['deliDivNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getDivColor(widget.deliMap['deliDiv']),
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(widget.deliMap['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getStatColor(widget.deliMap['stat']),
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
                      return _buildDeliItemCard(context: context, item: item);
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

  Widget _buildDeliItemCard(
      {required BuildContext context, required Map<String, dynamic> item}) {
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
                  '${item['itemNm']}(${item['deliQty'].toInt()}${item['unitNm']})',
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
          const SizedBox(height: 10),
          Row(
            children: [
              _buildFixButton(),
              const SizedBox(width: 10),
              _buildRtnButton(context: context, item: item),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFixButton() {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        onPressed: () {},
        child: const Text('확정'),
      ),
    );
  }

  Widget _buildRtnButton(
      {required BuildContext context, required Map<String, dynamic> item}) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        onPressed: () => _submitRtn(item: item),
        child: const Text('반품'),
      ),
    );
  }
}
