// lib/model/app_state.dart

/// 앱 전반의 상태를 담는 데이터 모델
class AppState {
  final int basketCount;
  final int notificationCount;
  final int navIndex;
  final Categories ctgry;

  const AppState({
    this.basketCount = 0,
    this.notificationCount = 0,
    this.navIndex = 0,
    this.ctgry = const Categories(),
  });

  /// 값 변경 시 편하게 복제할 수 있는 copyWith
  AppState copyWith({
    int? basketCount,
    int? notificationCount,
    int? navIndex,
    Categories? ctgry,
  }) {
    return AppState(
      basketCount: basketCount ?? this.basketCount,
      notificationCount: notificationCount ?? this.notificationCount,
      navIndex: navIndex ?? this.navIndex,
      ctgry: ctgry ?? this.ctgry,
    );
  }
}

// lib/model/categories.dart

class Categories {
  final List<String> mainCtgry;
  final List<String> midCtgry;
  final List<String> subCtgry;

  const Categories({
    this.mainCtgry = const [],
    this.midCtgry = const [],
    this.subCtgry = const [],
  });

  Categories copyWith({
    List<String>? mainCtgry,
    List<String>? midCtgry,
    List<String>? subCtgry,
  }) {
    return Categories(
      mainCtgry: mainCtgry ?? this.mainCtgry,
      midCtgry: midCtgry ?? this.midCtgry,
      subCtgry: subCtgry ?? this.subCtgry,
    );
  }

  factory Categories.fromJson(Map<String, dynamic> json) {
    // 백엔드가 List<Map> 형태로 내려주면 적절히 변환
    final main = (json['mainCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    final mid = (json['midCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    final sub = (json['subCtgry'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        [];
    return Categories(mainCtgry: main, midCtgry: mid, subCtgry: sub);
  }

  Map<String, dynamic> toJson() => {
        'mainCtgry': mainCtgry,
        'midCtgry': midCtgry,
        'subCtgry': subCtgry,
      };
}
