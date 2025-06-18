import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/item_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/item_card.dart';
import 'package:industry_app_mobile/widget/filterbar/filter_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  final ItemService _itemService = ItemService();
  List<Map<String, dynamic>> _items = [];
  final List<String> _selectedFilters = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadItems() async {
    try {
      final items = await _itemService.getItemList();
      if (!mounted) return;
      setState(() {
        _items = items;
      });
    } catch (e) {
      debugPrint('error: $e');
      if (!mounted) return;
      setState(() {
        _items = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('아이템을 불러오는 중에 에러가 발생했습니다.')),
      );
    }
  }

  /// 필터 버튼 눌렀을 때
  void _onFilterPressed() async {
    final result = await _showFilterModal(_selectedFilters);
    if (result != null) {
      setState(() {
        _selectedFilters
          ..clear()
          ..addAll(result);
      });
      // TODO: _loadItems() 호출 or _items 필터링
    }
  }

  /// BottomSheet를 띄우고, 선택된 필터 리스트를 리턴하는 메서드
  Future<List<String>?> _showFilterModal(List<String> initialFilters) {
    final tempSelected = List<String>.from(initialFilters);

    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return _buildFilterModalContent(ctx, tempSelected, setModalState);
        },
      ),
    );
  }

  /// 모달 내부를 그려주는 메서드 (높이 확보 + 탭 2개)
  Widget _buildFilterModalContent(
    BuildContext ctx,
    List<String> tempSelected,
    StateSetter setModalState,
  ) {
    const categories = ['Category A', 'Category B', 'Category C'];
    const manufacturers = ['Mnfct X', 'Mnfct Y', 'Mnfct Z'];

    // 화면 높이의 60% 만큼 고정
    final modalHeight = MediaQuery.of(ctx).size.height * 0.6;

    return DefaultTabController(
      length: 3,
      child: Container(
        height: modalHeight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // 1) 탭바
            // 녹색 테마의 TabBar
            const TabBar(
              // 인디케이터를 탭 전체 너비로
              indicatorSize: TabBarIndicatorSize.tab,
              // 탭 좌우 여백 없애기
              indicatorPadding: EdgeInsets.symmetric(
                horizontal: 5,
              ),
              // 색상 및 두께
              indicatorColor: Colors.green,
              indicatorWeight: 3,
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: '카테고리'),
                Tab(text: '제조사'),
                Tab(text: '가격'),
              ],
            ),
            const SizedBox(height: 8),
            // 2) 탭 뷰
            Expanded(
              child: TabBarView(
                children: [
                  // 첫 번째 탭: 카테고리 필터
                  SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((filter) {
                        final selected = tempSelected.contains(filter);
                        return ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          onSelected: (yes) {
                            setModalState(() {
                              if (yes) {
                                tempSelected.add(filter);
                              } else {
                                tempSelected.remove(filter);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  // 두 번째 탭: 제조사 필터
                  SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: manufacturers.map((filter) {
                        final selected = tempSelected.contains(filter);
                        return ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          onSelected: (yes) {
                            setModalState(() {
                              if (yes) {
                                tempSelected.add(filter);
                              } else {
                                tempSelected.remove(filter);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  // 두 번째 탭: 제조사 필터
                  SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: manufacturers.map((filter) {
                        final selected = tempSelected.contains(filter);
                        return ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          onSelected: (yes) {
                            setModalState(() {
                              if (yes) {
                                tempSelected.add(filter);
                              } else {
                                tempSelected.remove(filter);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 3) 적용 버튼
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, tempSelected),
                child: const Text('적용'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onRemoveFilter(String filter) {
    setState(() => _selectedFilters.remove(filter));
    // TODO: 필터 해제 후 아이템 재로드 or 필터링
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '품목 정보',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        showBasket: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 10,
          ),
          child: Column(
            children: [
              // 필터바
              FilterBar(
                selectedFilters: _selectedFilters,
                onFilterPressed: _onFilterPressed,
                onRemoveFilter: _onRemoveFilter,
              ),
              Expanded(
                  child: _items.isEmpty
                      ? const Center(
                          child: Text('데이터가 없습니다.'),
                        )
                      : GridView.builder(
                          itemCount: _items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.75,
                          ),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return ItemCard(
                              itemNm: item['itemNm'],
                              image: item['image1'],
                              price: item['price'],
                              mnfct: item['mnfct'],
                            );
                          },
                        ))
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
