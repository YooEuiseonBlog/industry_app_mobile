import 'package:flutter/material.dart';

/// 상단에 검색 다이얼로그를 띄워 결과를 Chip으로 표시하는 필터 바
/// onSearch: 다이얼로그에서 쉼표 입력 후 키워드를 리스트로 반환
/// onRemove: mobile Chip 삭제 시 해당 키워드를 반환
class SearchFilterBar extends StatefulWidget {
  final ValueChanged<List<String>> onSearch;
  final ValueChanged<String> onRemove;

  const SearchFilterBar({
    super.key,
    required this.onSearch,
    required this.onRemove,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  List<String> _keywords = [];

  Future<void> _openKeywordDialog() async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => const Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.all(16),
        child: _KeywordDialog(),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _keywords = result;
      });
      widget.onSearch(_keywords);
    }
  }

  void _removeKeyword(String kw) {
    setState(() {
      _keywords.remove(kw);
    });
    widget.onRemove(kw);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          if (_keywords.isNotEmpty)
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _keywords.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final kw = _keywords[idx];
                  return Chip(
                    backgroundColor: Colors.white,
                    label: Text(kw),
                    onDeleted: () => _removeKeyword(kw),
                  );
                },
              ),
            )
          else
            const Spacer(),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openKeywordDialog,
          ),
        ],
      ),
    );
  }
}

/// 다이얼로그: 쉼표 구분으로 키워드를 입력하고, Enter 시 분리하여 반환
class _KeywordDialog extends StatefulWidget {
  const _KeywordDialog({super.key});

  @override
  State<_KeywordDialog> createState() => _KeywordDialogState();
}

class _KeywordDialogState extends State<_KeywordDialog> {
  final TextEditingController _controller = TextEditingController();

  void _submit(String text) {
    final parts = text.split(',');
    final List<String> result = [];
    for (var part in parts) {
      final kw = part.trim();
      if (kw.isNotEmpty && !result.contains(kw)) {
        result.add(kw);
      }
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: '쉼표로 키워드를 구분하고 Enter를 누르세요',
        ),
        onSubmitted: _submit,
      ),
    );
  }
}
