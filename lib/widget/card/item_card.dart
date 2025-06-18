import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ItemCard extends StatefulWidget {
  final String itemNm;
  final double price;
  final String? image;
  final VoidCallback? onTap;
  final ValueChanged<int>? onQuantityChanged;
  final bool resetToggle;

  const ItemCard({
    super.key,
    this.onTap,
    this.onQuantityChanged,
    this.resetToggle = false,
    required this.itemNm,
    this.price = 0.0,
    this.image,
  });

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  bool _showQuantityController = false;
  int _quantity = 0;

  // ─── 위젯 재빌드 시 호출: resetToggle이 바뀌면 내부 상태 초기화 ───
  @override
  void didUpdateWidget(covariant ItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetToggle != oldWidget.resetToggle) {
      // 부모가 resetToggle을 토글했을 때만 동작
      _quantity = 0;
      _showQuantityController = false;
    }
  }

  String formatCurrency(num amount) {
    final formatter = NumberFormat.decimalPattern('ko_KR');
    return formatter.format(amount);
  }

  void _increment() {
    setState(() {
      _quantity++;
      if (!_showQuantityController) _showQuantityController = true;
    });
    // 수량 변경 콜백 호출
    widget.onQuantityChanged?.call(_quantity);
  }

  void _decrement() {
    if (_quantity > 0) {
      setState(() => _quantity--);
      widget.onQuantityChanged?.call(_quantity);
      if (_quantity == 0) {
        setState(() => _showQuantityController = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedPrice = formatCurrency(widget.price);

    return GestureDetector(
      onTap: widget.onTap,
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
                  // 1) 배경 이미지
                  Positioned.fill(
                    child: CachedNetworkImage(
                      imageUrl: widget.image ?? '',
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          const Center(child: CircularProgressIndicator()),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  ),

                  // 3) + 버튼 (컨트롤러 꺼져 있을 때만)
                  if (!_showQuantityController)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: IconButton.filled(
                        onPressed: _increment,
                        icon: const Icon(Icons.add, color: Colors.white),
                        tooltip: 'Add',
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.all(Colors.green),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          padding:
                              WidgetStateProperty.all(const EdgeInsets.all(4)),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),

                  // 4) 수량 컨트롤러 (켜져 있을 때만)
                  if (_showQuantityController)
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          //① 고정 너비를 줄 경우
                          // width: 120,

                          //② 최소 너비를 줄 경우 (내용물보다 작으면 120, 크면 내용물만큼)
                          constraints: const BoxConstraints(minWidth: 120),

                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                visualDensity: VisualDensity.compact,
                                onPressed: _decrement,
                              ),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add),
                                visualDensity: VisualDensity.compact,
                                onPressed: _increment,
                              ),
                            ],
                          ),
                        ),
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
                    widget.itemNm,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$formattedPrice원',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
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

class LikeButton extends StatelessWidget {
  final String? like;
  final ValueChanged<String>? onChanged;
  const LikeButton({
    super.key,
    this.like = 'N',
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // onChanged 콜백이 있을 때만 실행
        if (onChanged != null) {
          // 현재 값의 반대값을 전달
          final newValue = like == 'Y' ? 'N' : 'Y';
          onChanged!.call(newValue);
        }
      },
      child: like == 'Y'
          ? const Icon(
              Icons.favorite,
              size: 25,
              color: Colors.red,
            )
          : const Icon(
              Icons.favorite_border,
              size: 25,
              color: Colors.white,
            ),
    );
  }
}
