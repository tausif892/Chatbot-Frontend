import 'package:flutter/material.dart';
import 'api_service_chat.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, String>> messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> handleSendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message to chat
    setState(() {
      messages.add({'sender': 'user', 'text': text});
      // Optional: add a placeholder bot message for loading indicator
      messages.add({'sender': 'bot', 'text': '...'});
    });
    _controller.clear();
    _scrollToBottom();

    // Fetch bot response
    String botResponse = await sendMessage(text);

    setState(() {
      // Replace the placeholder '...' with actual bot response
      int botIndex = messages.indexWhere(
        (msg) => msg['text'] == '...' && msg['sender'] == 'bot',
      );
      if (botIndex != -1) {
        messages[botIndex] = {'sender': 'bot', 'text': botResponse};
      } else {
        messages.add({'sender': 'bot', 'text': botResponse});
      }
    });

    _scrollToBottom();
  }

  Widget buildMessage(Map<String, String> message) {
    bool isUser = message['sender'] == 'user';
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: isUser ? Colors.black : Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message['text']!, style: TextStyle(color: Colors.white)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: Text('SCE InfoDesk Chat'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return buildMessage(messages[index]);
              },
            ),
          ),
          Divider(height: 1, color: Colors.white),
          Container(
            color: Colors.grey[900],
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: InputBorder.none,
                    ),
                    onSubmitted: handleSendMessage,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.white),
                  onPressed: () => handleSendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
