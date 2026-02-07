import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/gemini_service.dart';

class MedicalChatPage extends StatefulWidget {
  const MedicalChatPage({super.key});

  @override
  State<MedicalChatPage> createState() => _MedicalChatPageState();
}

class _MedicalChatPageState extends State<MedicalChatPage> {
  final GeminiService _geminiService = GeminiService();

  // User Definitions
  final ChatUser _currentUser = ChatUser(id: '1', firstName: 'Clinician');
  final ChatUser _geminiUser = ChatUser(
    id: '2',
    firstName: 'EMR Assistant',
    profileImage: "https://cdn-icons-png.flaticon.com/512/3774/3774299.png",
  );

  List<ChatMessage> _messages = [];
  List<ChatUser> _typingUsers = [];

  @override
  void initState() {
    super.initState();
    _loadChatHistory();
  }

  // --- Storage Logic ---
  Future<void> _loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedChats = prefs.getString('emr_chat_history');

    if (storedChats != null) {
      final List<dynamic> decoded = jsonDecode(storedChats);
      // DashChat's ChatMessage.fromJson handles conversion
      setState(() {
        _messages = decoded.map((e) => ChatMessage.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_messages.map((m) => m.toJson()).toList());
    await prefs.setString('emr_chat_history', encoded);
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('emr_chat_history');
    setState(() {
      _messages.clear();
    });
  }

  // --- Sending & Receiving Logic ---
  Future<void> _handleSendMessage(ChatMessage chatMessage) async {
    // 1. Add user message and show typing indicator
    setState(() {
      _messages.insert(0, chatMessage);
      _typingUsers.add(_geminiUser);
    });
    _saveChatHistory();

    // 2. Call the API
    try {
      String responseText = await _geminiService.generateModelResponse(chatMessage.text);

      // 3. Create and add bot message
      ChatMessage botMessage = ChatMessage(
        user: _geminiUser,
        createdAt: DateTime.now(),
        text: responseText,
      );

      setState(() {
        _messages.insert(0, botMessage);
        _typingUsers.remove(_geminiUser); // Hide typing indicator
      });
      _saveChatHistory();
    } catch (e) {
      setState(() {
        _typingUsers.remove(_geminiUser);
        _messages.insert(0, ChatMessage(
            user: _geminiUser,
            createdAt: DateTime.now(),
            text: "System Error: Unable to fetch response. Check your API key and connection."
        ));
      });
    }
  }

  // 4. Custom Markdown Renderer
  // Inside _MedicalChatPageState

  Widget _buildMarkdownMessage(
      ChatMessage message,
      ChatMessage? previousMessage,
      ChatMessage? nextMessage,
      ) {
    // Only apply markdown rendering to messages from the AI
    if (message.user.id == _geminiUser.id) {
      return Container(
        // Use the default bubble padding from DashChat
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          // Adjusted width constraint to give Markdown room
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: MarkdownBody(
          data: message.text,
          shrinkWrap: true,
          selectable: true,
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(fontSize: 16, color: Colors.black87),
            code: const TextStyle(
              backgroundColor: Color(0xFFF0F0F0),
              color: Colors.black,
              fontSize: 14,
            ),
            codeblockDecoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(6.0),
              border: Border.all(color: Colors.teal.shade200),
            ),
          ),
        ),
      );
    }

    // ⚠️ CORRECTED: Use a standard Flutter Text widget for the user's message
    // Note: The DashChat bubble container is drawn around this text automatically.
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        message.text,
        style: TextStyle(
          fontSize: 16,
          color: message.user.id == _currentUser.id ? Colors.white : Colors.black87,
        ),
      ),
    );
  }


  // --- UI Build ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("EMR Clinical Assistant"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear History",
            onPressed: _clearHistory,
          )
        ],
      ),
      body: DashChat(
        currentUser: _currentUser,
        typingUsers: _typingUsers,
        messageOptions: MessageOptions(
          currentUserContainerColor: Colors.blue.shade700,
          containerColor: Colors.grey.shade200,
          textColor: Colors.black87,
          currentUserTextColor: Colors.white,
          showOtherUsersAvatar: true,
          maxWidth: 800,
          showTime: true,
          // ⚠️ KEY: Apply the custom Markdown builder here
          messageTextBuilder: _buildMarkdownMessage,
        ),
        inputOptions: InputOptions(
          inputDecoration: InputDecoration(
            hintText: "Ask a clinical question...",
            filled: true,
            fillColor: Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
          alwaysShowSend: true,
          sendButtonBuilder: (send) => Container(
            margin: const EdgeInsets.only(left: 10),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade700,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: send,
            ),
          ),
        ),
        onSend: _handleSendMessage,
        messages: _messages,
      ),
    );
  }
}