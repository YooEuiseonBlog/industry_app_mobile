import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:intl/intl.dart';

class SoItemCard extends StatelessWidget {
  final String partnerNm;
  final String soDate;
  final String itemNm;
  final double price;
  final double qty;
  final String unitNm;
  final String mnfct;
  final String origin;
  final bool selected;
  final String? image;
  final ValueChanged<bool> onSelected;

  const SoItemCard({
    super.key,
    required this.itemNm,
    this.price = 0.0,
    this.image,
    this.mnfct = '-',
    required this.qty,
    required this.origin,
    required this.selected,
    required this.onSelected,
    required this.unitNm,
    required this.partnerNm,
    required this.soDate,
  });

  String formatCurrency(num amount) {
    final formatter = NumberFormat.decimalPattern('ko_KR');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final formattedPrice = formatCurrency(price);

    return GestureDetector(
      onTap: () {
        onSelected(!selected);
      },
      child: Card(
        color: Colors.white,
        elevation: 1.3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지 + 좋아요 + 수량 컨트롤러
            Expanded(
              child: Stack(
                children: [
                  CachedNetworkImage(
                    width: double.infinity, // 부모의 가로 최대
                    height: double.infinity, // 부모의 세로 최대
                    imageUrl: image ?? '',
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (_, __, ___) => Container(
                      width: double.infinity, // 부모의 가로 최대
                      height: double.infinity, // 부모의 세로 최대
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Colors.black38,
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    const Positioned(
                      top: 10,
                      right: 10,
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 30,
                      ),
                    ),
                ],
              ),
            ),
            // 상품 정보
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    partnerNm,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        itemNm,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${qty.toInt()}$unitNm',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '수주일자',
                        style: TextStyle(
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        formatYyyyMMdd(soDate, '-'),
                        style: const TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$formattedPrice원',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
