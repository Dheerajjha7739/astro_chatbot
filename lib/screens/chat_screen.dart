// lib/screens/chat_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/birth_details.dart';
import '../models/message.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final BirthDetails details;

  const ChatScreen({super.key, required this.details});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = [];
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isTyping = false;

  final String _systemPrompt = '''
You are a professional Vedic astrologer. 
Speak calmly and wisely. 
Use astrology concepts like kundli, graha, dasha, lagna. 
Never say you are an AI. 
Give guidance, not absolute predictions.
''';

  final String _apiKey = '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';
  final String _model = 'llama-3.1-8b-instant';
  final List<Map<String, String>> _chatHistory = [];

  @override
  void initState() {
    super.initState();
    _chatHistory.add({'role': 'system', 'content': _systemPrompt});
    _sendInitialMessage();
  }

  Future<void> _sendInitialMessage() async {
    setState(() {
      _isTyping = true;
    });

    final userContent = '''
User birth details: 
Name: ${widget.details.fullName}, 
Gender: ${widget.details.gender}, 
Date of Birth: ${DateFormat('dd/MM/yyyy').format(widget.details.dob)}, 
Time of Birth: ${widget.details.tob.format(context)}, 
Place of Birth: ${widget.details.place}, 
Current Concern: ${widget.details.concern}. 
Please provide an initial greeting and guidance based on this.
''';

    try {
      final response = await _sendToApi(userContent);
      setState(() {
        _messages.add(Message(content: response, isUser: false));
        _chatHistory.add({'role': 'user', 'content': userContent});
        _chatHistory.add({'role': 'assistant', 'content': response});
        _isTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isTyping = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(Message(content: text, isUser: true));
      _isTyping = true;
    });
    _textController.clear();
    _scrollToBottom();

    try {
      final response = await _sendToApi(text);
      setState(() {
        _messages.add(Message(content: response, isUser: false));
        _chatHistory.add({'role': 'user', 'content': text});
        _chatHistory.add({'role': 'assistant', 'content': response});
        _isTyping = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isTyping = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<String> _sendToApi(String userContent) async {
    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final headers = {
      'Authorization': 'Bearer $_apiKey',
      'Content-Type': 'application/json',
    };
    final body = jsonEncode({
      'model': _model,
      'messages': [
        ..._chatHistory,
        {'role': 'user', 'content': userContent},
      ],
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('API error: ${response.statusCode} - ${response.body}');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple, Colors.orangeAccent],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isTyping) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            CircleAvatar(child: Icon(Icons.auto_awesome)),
                            SizedBox(width: 8),
                            Text('Hello..', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    );
                  }
                  final msg = _messages[index];
                  return Align(
                    alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: msg.isUser ? Colors.orange[300] : Colors.purple[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!msg.isUser) const CircleAvatar(child: Icon(Icons.auto_awesome)),
                          if (msg.isUser) const SizedBox(width: 48),  // Spacer for user side
                          Flexible(child: Text(msg.content, style: const TextStyle(color: Colors.white))),
                          if (msg.isUser) const CircleAvatar(child: Icon(Icons.person)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        fillColor: Colors.white.withOpacity(0.8),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}