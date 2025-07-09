import 'dart:async';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/formatter/formats.dart';
import 'package:industry_app_mobile/widget/appbar/mobile_app_bar.dart';
import 'package:industry_app_mobile/widget/naviagtorbar/custom_bottom_navigation_bar.dart';

class ChatScreen extends StatefulWidget {
  final int chatRoomId;
  final String partnerCd;
  final String? partnerNm;
  final int partnerId;
  final String? userNm;

  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.partnerCd,
    this.partnerNm,
    required this.partnerId,
    this.userNm,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late Future<List<Map<String, dynamic>>> _messages;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '채팅',
        showBasket: false,
        showNotification: false,
        showSearch: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder(
                future: _messages,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final mData = snapshot.data;
                  return ListView.builder(
                    reverse: true,
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: mData?.length,
                    itemBuilder: (_, idx) {
                      final msg = mData?[idx];
                      final isMe = msg?['isMe'] as bool? ?? false;
                      final content = msg?['content'] as String? ?? '';
                      final regDate =
                          formatYyyyMMdd(msg?['regDate'] as String, '-');
                      final readYn = msg?['readYn'] as String?;

                      return _buildBubble(
                        content,
                        isMe,
                        regDate,
                        readYn: readYn,
                      );
                    },
                  );
                }),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.green,
                        )),
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: '메시지를 입력하세요',
                        border: InputBorder.none,
                      ),
                      onSubmitted: (val) {},
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    '전송',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }

  Widget _buildBubble(String text, bool isMe, String time, {String? readYn}) {
    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(maxWidth: 250),
              decoration: BoxDecoration(
                color: isMe ? Colors.green[400] : Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isMe ? Colors.white : Colors.black,
                ),
              ),
            ),
            Row(
              mainAxisAlignment:
                  isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                if (isMe && readYn != null)
                  Text(
                    readYn == 'Y' ? '읽음' : '안읽음',
                    style: TextStyle(
                      fontSize: 10,
                      color: readYn == 'Y' ? Colors.blue : Colors.grey,
                    ),
                  ),
                const SizedBox(width: 5),
                Text(
                  time,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
