import 'package:flutter/material.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/screen/mypage/item/item_dtl_screen.dart';
import 'package:industry_app_mobile/service/item_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/card/item_card.dart';
import 'package:industry_app_mobile/widget/card/item_control_card.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:provider/provider.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static const double _priceRangeMinValue = 0;
  static const double _priceRangeMaxValue = 100000;

  double minPrice = _priceRangeMinValue;
  double maxPrice = _priceRangeMaxValue;
  late RangeValues _selectedPriceRange;

  final ItemService _itemService = ItemService();
  List<Map<String, dynamic>> _items = [];
  List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    _selectedPriceRange = RangeValues(minPrice, maxPrice);
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await _itemService.getItemList(
        mainCtgryList:
            _selectedCategories.isNotEmpty ? _selectedCategories : null,
        midCtgryList: null,
        subCtgryList: null,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      debugPrint('ItemScreen._loadItems error: $e');
      if (!mounted) return;
      setState(() => _items = []);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('아이템을 불러오는 중에 에러가 발생했습니다.')),
      );
    }
  }

  void _onFiltersUpdated(
      List<String> categories, RangeValues priceRange) async {
    setState(() {
      _selectedCategories = categories;
      _selectedPriceRange = priceRange;
      minPrice = priceRange.start;
      maxPrice = priceRange.end;
    });
    await _loadItems();
  }

  void _onRemoveFilter(String label) async {
    const asciiTilde = '~';
    final priceLabel = () {
      if (minPrice == _priceRangeMinValue && maxPrice == _priceRangeMaxValue) {
        return null;
      } else if (minPrice == _priceRangeMinValue) {
        return '$asciiTilde ${maxPrice.toInt()}';
      } else if (maxPrice == _priceRangeMaxValue) {
        return '${minPrice.toInt()} $asciiTilde';
      }
      return '${minPrice.toInt()} $asciiTilde ${maxPrice.toInt()}';
    }();

    if (priceLabel != null && label == priceLabel) {
      setState(() {
        minPrice = _priceRangeMinValue;
        maxPrice = _priceRangeMaxValue;
        _selectedPriceRange = RangeValues(minPrice, maxPrice);
      });
    } else {
      setState(() => _selectedCategories.remove(label));
    }
    await _loadItems();
  }

  Future<void> _showFilterModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterModalContent(
        initialCategories: _selectedCategories,
        initialPriceRange: _selectedPriceRange,
        priceMin: _priceRangeMinValue,
        priceMax: _priceRangeMaxValue,
      ),
    );
    if (result != null) {
      _onFiltersUpdated(
        List<String>.from(result['categories'] as List),
        result['priceRange'] as RangeValues,
      );
    }
  }

  /// 화면 상단의 필터 바를 그려주는 위젯 메서드
  Widget _buildFilterBar() {
    // 선택된 카테고리 + 가격 레이블 합치기
    final display = [..._selectedCategories];
    if (_selectedPriceRange.start > _priceRangeMinValue ||
        _selectedPriceRange.end < _priceRangeMaxValue) {
      final label = _selectedPriceRange.start == _priceRangeMinValue
          ? '~ ${_selectedPriceRange.end.toInt()}'
          : _selectedPriceRange.end == _priceRangeMaxValue
              ? '${_selectedPriceRange.start.toInt()} ~'
              : '${_selectedPriceRange.start.toInt()} ~ ${_selectedPriceRange.end.toInt()}';
      display.add(label);
    }

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: display.map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(f),
                      backgroundColor: Colors.white,
                      onDeleted: () => _onRemoveFilter(f),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterModal,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '발주 등록',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showBasket: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Column(
            children: [
              _buildFilterBar(),
              const SizedBox(height: 8),
              Expanded(
                child: _items.isEmpty
                    ? const Center(child: Text('데이터가 없습니다.'))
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
                          return ItemControlCard(
                            itemNm: item['itemNm'],
                            image: item['image1'],
                            price: item['price'],
                            mnfct: item['mnfct'],
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ItemDtlScreen(
                                    itemNm: item['itemNm'],
                                    price: item['price'],
                                    unitNm: item['unitNm'] ?? '-',
                                    origin: item['origin'] ?? '-',
                                    mnfct: item['unitNm'] ?? '-',
                                    mainCtgry: item['mainCtgry'] ?? '-',
                                    midCtgry: item['midCtgry'] ?? '-',
                                    subCtgry: item['subCtgry'] ?? '-',
                                    images: [
                                      item['image1'],
                                      item['image2'],
                                      item['image3'],
                                      item['image4'],
                                      item['image5']
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}

/// Modal Content: 필터 옵션을 설정하는 StatefulWidget
class FilterModalContent extends StatefulWidget {
  final List<String> initialCategories;
  final RangeValues initialPriceRange;
  final double priceMin;
  final double priceMax;

  const FilterModalContent({
    super.key,
    required this.initialCategories,
    required this.initialPriceRange,
    required this.priceMin,
    required this.priceMax,
  });

  @override
  State<FilterModalContent> createState() => _FilterModalContentState();
}

class _FilterModalContentState extends State<FilterModalContent> {
  late List<String> categories;
  late RangeValues range;

  @override
  void initState() {
    super.initState();
    categories = List.from(widget.initialCategories);
    range = widget.initialPriceRange;
  }

  @override
  Widget build(BuildContext context) {
    final mainCtgry = context.read<AppStateProvider>().state.ctgry.mainCtgry;

    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: Colors.green,
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey,
              tabs: [Tab(text: '카테고리'), Tab(text: '가격')],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                children: [
                  // 카테고리 선택
                  SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: mainCtgry.map((c) {
                        final sel = categories.contains(c);
                        return ChoiceChip(
                          label: Text(c),
                          selected: sel,
                          onSelected: (yes) {
                            setState(() {
                              if (yes) {
                                categories.add(c);
                              } else {
                                categories.remove(c);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  // 가격 선택
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${range.start.toInt()}원 ~ ${range.end.toInt()}원',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      RangeSlider(
                        values: range,
                        min: widget.priceMin,
                        max: widget.priceMax,
                        divisions: ((widget.priceMax - widget.priceMin) ~/ 1000)
                            .toInt(),
                        labels: RangeLabels(
                          range.start.toInt().toString(),
                          range.end.toInt().toString(),
                        ),
                        onChanged: (r) => setState(() => range = r),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.pop(context, {
                  'categories': categories,
                  'priceRange': range,
                }),
                child: const Text('적용',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
