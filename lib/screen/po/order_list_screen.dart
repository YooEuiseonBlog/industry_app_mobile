import 'package:flutter/material.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: MobileAppBar(
        title: Text('발주 관리'),
      ),
      body: Column(
        children: [
          Text('222-2222'),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(),
    );
  }
}
