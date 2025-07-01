import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';

/// 공통 Card + ExpansionTile 섹션 위젯
class ExpandableSection extends StatelessWidget {
  /// 섹션 제목
  final String title;

  /// 처음 열려있을지 여부
  final bool initiallyExpanded;

  /// 펼침/접힘 상태가 바뀔 때 호출
  final ValueChanged<bool>? onExpansionChanged;

  /// 섹션 안에 들어갈 자식 위젯 리스트
  final List<Widget> children;

  final CrossAxisAlignment? crossAxisAlignment;

  const ExpandableSection({
    super.key,
    required this.title,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    required this.children,
    this.crossAxisAlignment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.withOpacity(0.5),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 5,
          ),
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 5,
          ),
          backgroundColor: Colors.white,
          collapsedBackgroundColor: Colors.white,
          iconColor: Colors.grey.withOpacity(0.7),
          collapsedIconColor: Colors.grey.withOpacity(0.7),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          initiallyExpanded: initiallyExpanded,
          onExpansionChanged: onExpansionChanged,
          expandedCrossAxisAlignment: crossAxisAlignment,
          children: children,
        ),
      ),
    );
  }
}

/// 레이블-값 형태 정보를 한 줄씩 표시하는 위젯
class InfoRow extends StatelessWidget {
  /// 왼쪽 레이블 텍스트
  final String label;

  /// 오른쪽에 표시할 값, String 또는 Widget
  final dynamic value;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    Widget valueWidget;
    if (value is String) {
      valueWidget = Text(
        getOrHyphen(value),
        style: const TextStyle(fontSize: 14),
      );
    } else if (value is Widget) {
      valueWidget = value as Widget;
    } else {
      valueWidget = Text(
        value?.toString() ?? '-',
        style: const TextStyle(fontSize: 14),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          valueWidget,
        ],
      ),
    );
  }
}
