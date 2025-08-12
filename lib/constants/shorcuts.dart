import 'package:flutter/material.dart';
import 'package:industry_app_mobile/screen/auction/auction_screen.dart';
import 'package:industry_app_mobile/screen/deli/req_deli_list_screen.dart';
import 'package:industry_app_mobile/screen/outwh/out_wh_screen.dart';
import 'package:industry_app_mobile/screen/po/order_list_screen.dart';
import 'package:industry_app_mobile/screen/po/order_screen.dart';
import 'package:industry_app_mobile/screen/resdeli/res_deli_screen.dart';
import 'package:industry_app_mobile/screen/so/so_screen.dart';
import 'package:industry_app_mobile/screen/stck/stck_list_screen.dart';

final poShortcuts = [
  {
    'icon': Icons.shopping_cart,
    'label': '발주등록',
    'onTap': (BuildContext cxt) {
      // 예: Navigator.of(cxt).push(...)
      debugPrint('발주관리');
      Navigator.push(
          cxt, MaterialPageRoute(builder: (_) => const OrderScreen()));
    },
    'color': Colors.yellow.shade700,
  },
  {
    'icon': Icons.description,
    'label': '발주내역',
    'onTap': (BuildContext cxt) {
      Navigator.push(
          cxt, MaterialPageRoute(builder: (_) => const OrderListScreen()));
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.gavel,
    'label': '경매',
    'onTap': (BuildContext cxt) {
      Navigator.push(
        cxt,
        MaterialPageRoute(
          builder: (_) => const AuctionScreen(),
          settings: const RouteSettings(
            name: 'auction',
          ),
        ),
      );
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송관리',
    'onTap': (BuildContext cxt) {
      Navigator.push(
          cxt,
          MaterialPageRoute(
              builder: (_) => const ResDeliScreen(),
              settings: const RouteSettings(name: 'resDeliList')));
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.inventory,
    'label': '재고',
    'onTap': (BuildContext cxt) {
      Navigator.push(
          cxt, MaterialPageRoute(builder: (_) => const StckListScreen()));
    },
    'color': Colors.purple.shade700,
  },
];

final soShortcuts = [
  {
    'icon': Icons.description,
    'label': '수주관리',
    'onTap': (BuildContext cxt) {
      debugPrint('수주관리 tapped');
      Navigator.of(cxt).push(
        MaterialPageRoute(
          builder: (_) => const SoScreen(),
        ),
      );
    },
    'color': Colors.orange.shade700,
  },
  {
    'icon': Icons.gavel,
    'label': '경매',
    'onTap': (BuildContext cxt) {
      Navigator.push(
        cxt,
        MaterialPageRoute(
          builder: (_) => const AuctionScreen(),
          settings: const RouteSettings(
            name: 'auction',
          ),
        ),
      );
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.exit_to_app,
    'label': '출고요청',
    'onTap': (BuildContext cxt) {
      debugPrint('출고요청 tapped');
      Navigator.of(cxt).push(
        MaterialPageRoute(
          builder: (_) => const OutWhScreen(),
        ),
      );
    },
    'color': Colors.blue.shade700,
  },
  {
    'icon': Icons.local_shipping,
    'label': '배송요청',
    'onTap': (BuildContext cxt) {
      Navigator.push(
          cxt,
          MaterialPageRoute(
              builder: (_) => const ReqDeliListScreen(),
              settings: const RouteSettings(name: 'deliList')));
    },
    'color': Colors.green.shade700,
  },
  {
    'icon': Icons.inventory,
    'label': '재고',
    'onTap': (BuildContext cxt) {
      Navigator.push(
          cxt, MaterialPageRoute(builder: (_) => const StckListScreen()));
    },
    'color': Colors.purple.shade700,
  },
];
