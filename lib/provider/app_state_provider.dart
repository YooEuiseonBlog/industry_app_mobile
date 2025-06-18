import 'package:industry_app_mobile/model/app_state.dart';
import 'package:industry_app_mobile/provider/generic_provider.dart';

/// AppState 모델을 관리하는 Provider
class AppStateProvider extends GenericProvider<AppState> {
  AppStateProvider() : super(const AppState());

  /// 장바구니 수량 설정
  void setBasketCount(int count) {
    state = state.copyWith(basketCount: count);
  }

  /// 장바구니 수량 증가
  void addBasket(int qty) {
    state = state.copyWith(basketCount: state.basketCount + qty);
  }

  /// 장바구니 수량 감소
  void removeBasket(int qty) {
    final newCount =
        (state.basketCount - qty).clamp(0, double.infinity).toInt();
    state = state.copyWith(basketCount: newCount);
  }

  /// 알림 개수 설정
  void setNotificationCount(int count) {
    state = state.copyWith(notificationCount: count);
  }

  /// 알림 개수 1 증가
  void incrementNotification() {
    state = state.copyWith(notificationCount: state.notificationCount + 1);
  }

  /// 알림 개수 0으로 초기화
  void clearNotification() {
    state = state.copyWith(notificationCount: 0);
  }

  /// 하단 네비게이션 인덱스 설정
  void setNavIndex(int index) {
    state = state.copyWith(navIndex: index);
  }

  // ───────────────────────────────────────────────────────────

  /// 전체 카테고리 맵을 한 번에 설정
  void setCategories(Map<String, List<String>> categories) {
    state = state.copyWith(ctgry: categories);
  }

  /// 특정 카테고리(key)에 리스트를 대체 설정
  void updateCategory(String key, List<String> values) {
    final newMap = Map<String, List<String>>.from(state.ctgry)..[key] = values;
    state = state.copyWith(ctgry: newMap);
  }

  /// 특정 카테고리(key)에 항목(item) 하나 추가
  void addCategoryItem(String key, String item) {
    final current = state.ctgry[key] ?? <String>[];
    if (!current.contains(item)) {
      final newList = List<String>.from(current)..add(item);
      updateCategory(key, newList);
    }
  }

  /// 특정 카테고리(key)에서 항목(item) 하나 제거
  void removeCategoryItem(String key, String item) {
    final current = state.ctgry[key];
    if (current != null && current.contains(item)) {
      final newList = List<String>.from(current)..remove(item);
      updateCategory(key, newList);
    }
  }

  /// 모든 카테고리 초기화(빈 맵)
  void clearCategories() {
    state = state.copyWith(ctgry: const <String, List<String>>{});
  }
}
