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
}
