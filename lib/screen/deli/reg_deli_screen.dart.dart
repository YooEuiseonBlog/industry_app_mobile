import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:industry_app_mobile/formatter/formatters.dart';
import 'package:industry_app_mobile/helper/help_methods.dart';
import 'package:industry_app_mobile/model/app_state.dart';
import 'package:industry_app_mobile/provider/app_state_provider.dart';
import 'package:industry_app_mobile/provider/user_provider.dart';
import 'package:industry_app_mobile/service/deli_service.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class RegDeliScreen extends StatefulWidget {
  const RegDeliScreen({
    super.key,
  });

  @override
  State<RegDeliScreen> createState() => _RegDeliScreenState();
}

class _RegDeliScreenState extends State<RegDeliScreen> {
  // 선택된 key 값을 저장할 변수
  String? _selectedDeliComKey;
  String? _selectedDeliComDivKey;
  String? _selectedPartnerKey;
  DateTime? _selectedDeliDate;

  String? _sZipCd;
  String? _sAddr;

  String? _eZipCd;
  String? _eAddr;

  // 실제 Dropdown 에 뿌릴 ComCode 리스트
  late List<Map<String, dynamic>> _deliComList;
  late List<ComCode> _deliComDivList;
  late TextEditingController _deliDateController;
  final TextEditingController _mngrNmController = TextEditingController();
  final TextEditingController _mngrPhoneController = TextEditingController();
  final TextEditingController _carNoController = TextEditingController();
  final TextEditingController _deliFeeController = TextEditingController();
  final TextEditingController _invcNoFeeController = TextEditingController();
  final TextEditingController _sAddrController = TextEditingController();
  final TextEditingController _sAddrDtlController = TextEditingController();

  final TextEditingController _eAddrController = TextEditingController();
  final TextEditingController _eAddrDtlController = TextEditingController();

  /// 배송 담당자, 전화번호, 업체명 입력용 컨트롤러
  final TextEditingController _modalMngrController = TextEditingController();
  final TextEditingController _modalPhoneController = TextEditingController();
  final TextEditingController _modalVendorController = TextEditingController();

  final FocusNode _sAddrDtlFocusNode = FocusNode();
  final FocusNode _eAddrDtlFocusNode = FocusNode();

  final DeliService _deliService = DeliService();

  List<Map<String, dynamic>> _partnerList = [];

  bool get _enabled => _selectedDeliComKey == '99';

  @override
  void initState() {
    super.initState();
    _initDate();
    _initDeliComDivList();
    _initDeliComList();
    _initUserAddress();
    _initOutWhPartnerList();
  }

  @override
  void dispose() {
    _eAddrController.dispose();
    _eAddrDtlController.dispose();
    _modalMngrController.dispose();
    _modalPhoneController.dispose();
    _modalVendorController.dispose();
    _eAddrDtlFocusNode.dispose();
    _sAddrDtlFocusNode.dispose();
    _deliDateController.dispose();
    _mngrNmController.dispose();
    _mngrPhoneController.dispose();
    _carNoController.dispose();
    _deliFeeController.dispose();
    _invcNoFeeController.dispose();
    _sAddrController.dispose();
    _sAddrDtlController.dispose();
    super.dispose();
  }

  void _initDate() {
    final now = DateTime.now();
    _selectedDeliDate = now;
    _deliDateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(now),
    );
  }

  void _initDeliComDivList() {
    // 배송업체 구분 리스트 (division)
    final respDeliComDivList =
        context.read<AppStateProvider>().state.comCodes['deliComDiv'] ?? [];
    _deliComDivList = [
      const ComCode(key: '-1', name: '선택'),
      ...respDeliComDivList,
    ];
    _selectedDeliComDivKey = _deliComDivList.first.key;
  }

  void _initDeliComList() {
    // 배송업체 리스트 (직접입력 옵션 포함)
    final providerList = context.read<AppStateProvider>().state.deliComList;
    _deliComList = [
      {'deliComId': '-1', 'deliComNm': '선택'},
      ...providerList,
      {'deliComId': '99', 'deliComNm': '직접입력'},
    ];
    _selectedDeliComKey = _deliComList.first['deliComId'] as String;
  }

  void _initUserAddress() {
    // 로그인한 사용자 기본 주소
    final userState = context.read<UserProvider>().state;
    _sZipCd = userState.zipCd;
    _sAddr = userState.addr;
    _sAddrController.text = '[$_sZipCd] $_sAddr';
    _sAddrDtlController.text = userState.addrDtl;
  }

  Future<void> _initOutWhPartnerList() async {
    final respPartnerList = await _deliService.selectOutWhPartnerList();
    setState(() {
      _partnerList = [
        {
          'partnerCd': '-1',
          'partnerNm': '선택',
        },
        ...respPartnerList,
      ];
      _selectedPartnerKey = _partnerList.first['partnerCd'];
    });
  }

  void _showManagerModal() {
    setState(() {
      _selectedDeliComDivKey = '-1';
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── 헤더 ───────────────────────────────────
          Container(
            height: 50,
            decoration: const BoxDecoration(
              color: Colors.green, // 이미지의 그린 컬러
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    '배송 담당자 정보 입력',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // 닫기 버튼
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // ─── 본문 ───────────────────────────────────
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '업체명',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: _buildTextField(
                        hintText: '업체명',
                        controller: _modalVendorController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '유형',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: _buildDropdownWithDeliComDiv(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 담당자명
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '담당자',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: _buildTextField(
                        hintText: '담당자',
                        controller: _modalMngrController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '전화번호',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: _buildTextField(
                        hintText: '전화번호',
                        controller: _modalPhoneController,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                  ),
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _mngrNmController.text = _modalMngrController.text;
                        _mngrPhoneController.text = _modalPhoneController.text;
                        // 업체명도 원한다면 반영
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('저장'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await pickDate(
      context: context,
      initial: _selectedDeliDate ?? DateTime.now(),
      title: '배송일자',
    );

    if (picked != null) {
      setState(() {
        _selectedDeliDate = picked;
        _deliDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '배송 등록',
        showSearch: false,
        showBasket: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(controller: _invcNoFeeController, hintText: '송장번호'),
            const SizedBox(height: 30),
            _buildDropdownWithButton(),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _mngrNmController,
              hintText: '배송 담당자',
              enabled: _enabled,
            ),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _mngrPhoneController,
              hintText: '담당자 전화번호',
              enabled: _enabled,
            ),
            const SizedBox(height: 30),
            _buildDatePicker(),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _carNoController,
              hintText: '차량번호',
            ),
            const SizedBox(height: 10),
            _buildTextField(
              controller: _deliFeeController,
              hintText: '배송비',
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsFormatter(),
              ],
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            const Text(
              '출발',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildAddrPicker(
              controller: _sAddrController,
              hintText: '출발지 주소',
              onTap: () async {
                final juso = await showAddressSearch(context: context);
                if (juso != null) {
                  _sZipCd = juso.zipNo;
                  _sAddr = juso.roadAddr;
                  _sAddrController.text = '[$_sZipCd] $_sAddr';
                  _sAddrDtlFocusNode.requestFocus();
                }
              },
            ),
            const SizedBox(height: 10),
            _buildTextField(
              focusNode: _sAddrDtlFocusNode,
              controller: _sAddrDtlController,
              hintText: '출발지 상세 주소',
            ),
            const SizedBox(height: 20),
            const Text(
              '도착',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildDropdownWithPartner(),
            const SizedBox(height: 10),
            _buildAddrPicker(
              controller: _eAddrController,
              hintText: '도착지 주소',
              onTap: () async {
                final juso = await showAddressSearch(context: context);
                if (juso != null) {
                  _eZipCd = juso.zipNo;
                  _eAddr = juso.roadAddr;
                  _eAddrController.text = '[$_eZipCd] $_eAddr';
                  _eAddrDtlFocusNode.requestFocus();
                }
              },
            ),
            const SizedBox(height: 10),
            _buildTextField(
              focusNode: _eAddrDtlFocusNode,
              controller: _eAddrDtlController,
              hintText: '도착지 상세 주소',
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }

  Container _buildDatePicker() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey,
        ),
      ),
      child: TextField(
        controller: _deliDateController,
        textAlignVertical: TextAlignVertical.center,
        decoration: const InputDecoration(
          border: InputBorder.none,
          suffixIcon: Icon(
            Icons.calendar_today,
            color: Colors.green,
          ),
        ),
        readOnly: true,
        onTap: _pickDate,
      ),
    );
  }

  Container _buildTextField(
      {required TextEditingController controller,
      FocusNode? focusNode,
      String? hintText,
      bool? enabled,
      List<TextInputFormatter>? inputFormatters,
      TextInputType? keyboardType}) {
    return Container(
      alignment: Alignment.center,
      height: 48,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey,
        ),
      ),
      child: TextField(
        focusNode: focusNode,
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        enabled: enabled,
        controller: controller,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
      ),
    );
  }

  /// 드롭다운 + 버튼 위젯
  Widget _buildDropdownWithButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          // 1) 드롭다운
          Expanded(
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              dropdownColor: Colors.white,
              value: _selectedDeliComKey,
              isExpanded: true,
              items: _deliComList.map((com) {
                return DropdownMenuItem<String>(
                  value: com['deliComId'] as String,
                  child: Text(com['deliComNm'] as String),
                );
              }).toList(),
              onChanged: (newKey) {
                setState(() {
                  _selectedDeliComKey = newKey;
                });
              },
            ),
          ),

          // 2) 버튼
          IconButton(
            style: IconButton.styleFrom(
              iconSize: 30,
              foregroundColor: Colors.green,
            ),
            icon: const Icon(Icons.add),
            onPressed: _showManagerModal,
          ),
        ],
      ),
    );
  }

  /// 드롭다운 + 버튼 위젯
  Widget _buildDropdownWithDeliComDiv() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        dropdownColor: Colors.white,
        value: _selectedDeliComDivKey,
        isExpanded: true,
        items: _deliComDivList.map((com) {
          return DropdownMenuItem<String>(
            value: com.key,
            child: Text(
              com.name,
            ),
          );
        }).toList(),
        onChanged: (newKey) {
          setState(() {
            _selectedDeliComDivKey = newKey;
          });
        },
      ),
    );
  }

  /// 드롭다운 + 버튼 위젯
  Widget _buildDropdownWithPartner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        dropdownColor: Colors.white,
        value: _selectedPartnerKey,
        isExpanded: true,
        items: _partnerList.map((partner) {
          return DropdownMenuItem<String>(
            value: partner['partnerCd'],
            child: Text(
              partner['partnerNm'],
            ),
          );
        }).toList(),
        onChanged: (newKey) {
          final selectedPartner = _partnerList
              .where((p) => (p['partnerCd'] as String?) == newKey)
              .first;
          setState(() {
            _selectedPartnerKey = newKey;
            _eAddrController.text =
                '[${selectedPartner['zipCd']}] ${selectedPartner['addr']}';
            _eAddrDtlController.text =
                selectedPartner['addrDtl'] as String? ?? '';
          });
        },
      ),
    );
  }

  Container _buildAddrPicker({
    required TextEditingController controller,
    String? hintText,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey,
        ),
      ),
      child: TextField(
        controller: controller,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          suffixIcon: const Icon(
            Icons.pin_drop,
            color: Colors.green,
            size: 28,
          ),
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
        readOnly: true,
        onTap: onTap,
      ),
    );
  }
}
