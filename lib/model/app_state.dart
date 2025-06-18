// lib/model/app_state.dart

/// 앱 전반의 상태를 담는 데이터 모델
class AppState {
  final int basketCount;
  final int notificationCount;
  final int navIndex;
  final Map<String, List<String>> ctgry;

  const AppState({
    this.basketCount = 0,
    this.notificationCount = 0,
    this.navIndex = 0,
    this.ctgry = const <String, List<String>>{}, // 기본 빈 맵
  });

  /// 값 변경 시 편하게 복제할 수 있는 copyWith
  AppState copyWith({
    int? basketCount,
    int? notificationCount,
    int? navIndex,
    Map<String, List<String>>? ctgry, // ctgry 추가
  }) {
    return AppState(
      basketCount: basketCount ?? this.basketCount,
      notificationCount: notificationCount ?? this.notificationCount,
      navIndex: navIndex ?? this.navIndex,
      ctgry: ctgry ?? this.ctgry, // ctgry 반영
    );
  }
}
