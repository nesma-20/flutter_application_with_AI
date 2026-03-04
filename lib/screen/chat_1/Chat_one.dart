import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/message.dart';
import 'package:chat_bubbles/bubbles/bubble_special_three.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/api/api.dart';

class ChatOne extends StatefulWidget {
  const ChatOne({super.key});

  @override
  State<ChatOne> createState() => _ChatOneState();
}

class _ChatOneState extends State<ChatOne> {
  TextEditingController textEditingController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> message = [];

  final List<String> quickReplies = [
    "أذكار الصباح",
    "حكم الوضوء",
    "فضل الصلاة",
    "كيفية التوبة",
  ];

  bool isLoading = false;

  final Color mainPurple = const Color(0xFF6A1B9A); // أهدأ من السابق
  final Color lightPurple = const Color(0xFFF3E5F5);
  final Color userBubble = const Color(0xFF8E24AA);

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> encodedList = message
        .map((msg) => jsonEncode({'text': msg.text, 'isUser': msg.isUser}))
        .toList();
    await prefs.setStringList('chat_history', encodedList);
  }

  Future<void> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? savedList = prefs.getStringList('chat_history');
    if (savedList != null) {
      setState(() {
        message = savedList.map((msg) {
          Map<String, dynamic> map = jsonDecode(msg);
          return Message(text: map['text'], isUser: map['isUser']);
        }).toList();
      });
      _scrollToBottom();
    }
  }

  void _handleSend() async {
    if (textEditingController.text.trim().isEmpty) return;

    String q = textEditingController.text;
    FocusScope.of(context).unfocus();

    setState(() {
      message.add(Message(text: q, isUser: true));
      isLoading = true;
    });

    textEditingController.clear();
    _scrollToBottom();
    saveMessages();

    try {
      String response = await getChatResponse(q);
      setState(() {
        message.add(Message(text: response, isUser: false));
      });
      _scrollToBottom();
      saveMessages();
    } catch (_) {
      setState(() {
        message.add(Message(text: "عذراً، حدث خطأ في الاتصال.", isUser: false));
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: lightPurple,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: mainPurple,
        title: const Text(
          "المساعد الديني",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white),
            onPressed: _showDeleteDialog,
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            /// ====== الرسائل ======
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 20,
                  ),
                  itemCount: message.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BubbleSpecialThree(
                        isSender: message[index].isUser,
                        text: message[index].text,
                        color: message[index].isUser
                            ? userBubble
                            : const Color(0xFFF1F1F1),
                        tail: true,
                        textStyle: TextStyle(
                          color: message[index].isUser
                              ? Colors.white
                              : Colors.black87,
                          fontSize: 15,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            /// ====== الإدخال + الاقتراحات ======
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.only(bottom: bottomInset),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),

                  /// Chips محسّنة
                  SizedBox(
                    height: 45,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: quickReplies.map((text) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: ActionChip(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              label: Text(
                                text,
                                style: const TextStyle(fontSize: 13),
                              ),
                              onPressed: () {
                                textEditingController.text = text;
                                _handleSend();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// حقل الإدخال المحسّن
                  _buildModernInput(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: textEditingController,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  hintText: "اسألي هنا...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 48,
            width: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: mainPurple,
                iconColor: Colors.white,
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
                elevation: 2,
              ),
              onPressed: _handleSend,
              child: const Icon(Icons.send_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("تصفية المحادثة"),
        content: const Text("هل تريد مسح السجل بالكامل؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("لا"),
          ),
          TextButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('chat_history');
              setState(() => message.clear());
              Navigator.pop(context);
            },
            child: const Text("نعم، امسح"),
          ),
        ],
      ),
    );
  }
}
