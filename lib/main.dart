import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:industry_app_mobile/observer/route_observer.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/provider/user_provider.dart';
import 'package:industry_app_mobile/screen/home/home_screen.dart';
import 'package:industry_app_mobile/screen/login/login_screen.dart';
import 'package:industry_app_mobile/screen/mypage/my_page_screen.dart';
import 'package:provider/provider.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

Future<void> main() async {
  // Flutter 엔진 초기화
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = MyHttpOverrides();
  Widget firstPage = const LoginScreen();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AppStateProvider(),
        ),
      ],
      child: MainApp(homePage: firstPage),
    ),
  );
}

// 1) 커스텀 ScrollBehavior 정의
class NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child; // 글로우 효과 없이 그냥 child만 리턴
  }
}

class MainApp extends StatelessWidget {
  final Color aetteulloGreen = const Color(0xFF0DA45F);
  final Widget homePage;
  const MainApp({
    super.key,
    required this.homePage,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 화면 터치 시 키보드 숨김 처리
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);
        if (!currentFocus.hasPrimaryFocus &&
            currentFocus.focusedChild != null) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: NoGlowScrollBehavior(),
        // 1. 로컬라이제이션 델리게이트 등록
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // 2. 지원할 로케일 지정
        supportedLocales: const [
          Locale('en', 'US'),
          Locale('ko', 'KR'),
        ],
        themeMode: ThemeMode.light, // 다크모드 무시
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: aetteulloGreen,
            primary: aetteulloGreen,
            // ... 기타 색들
          ),
          scaffoldBackgroundColor: Colors.white,
          // ----------------------------------------------------
          // 1) ExpansionTile 기본 Divider를 투명으로 (상단·하단 경계선)
          dividerColor: Colors.transparent,
          // 2) 터치 스플래시 / 하이라이트 이펙트 제거
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          // 3) ExpansionTile 배경(접힌/펼친) 모두 투명
          expansionTileTheme: const ExpansionTileThemeData(
            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            // (필요하다면) 기본 tilePadding 과 childrenPadding 도 여기서 설정 가능
            // tilePadding: EdgeInsets.zero,
            // childrenPadding: EdgeInsets.symmetric(horizontal: 16),
          ),
          // ----------------------------------------------------
          // AppBar 전역 배경색을 흰색으로
          appBarTheme: const AppBarTheme(
            scrolledUnderElevation: 0,
            backgroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
          // 탭바 레이블 패딩 전역 제거
          tabBarTheme: const TabBarTheme(
            labelPadding: EdgeInsets.zero,
          ),
        ),
        navigatorObservers: [routeObserver],
        home: homePage, // 자동로그인 분기 반영
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/mypage': (context) => const MyPageScreen(),
        },
      ),
    );
  }
}
