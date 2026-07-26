import 'package:flutter/material.dart';

import '../services/chat_service.dart';
import '../theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  final List<ChatMessage> _messages = [];

  bool _isSending = false;

  @override
  void initState() {
    super.initState();

    _messages.add(
      const ChatMessage(
        message:
            'Hello! I am the MaizeScan Assistant. '
            'Ask me about maize diseases, symptoms, '
            'treatment, prevention, or scanning tips.',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage({
    String? quickMessage,
  }) async {
    if (_isSending) return;

    final message = (
      quickMessage ??
      _messageController.text
    ).trim();

    if (message.isEmpty) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _messages.add(
        ChatMessage(
          message: message,
          isUser: true,
        ),
      );

      _messageController.clear();
      _isSending = true;
    });

    _scrollToBottom();

    try {
      final chatbotResponse =
          await ChatService.sendMessage(
        message: message,
      );

      if (!mounted) return;

      setState(() {
        _messages.add(
          ChatMessage(
            message: chatbotResponse,
            isUser: false,
          ),
        );

        _isSending = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          ChatMessage(
            message: error
                .toString()
                .replaceFirst('Exception: ', ''),
            isUser: false,
            isError: true,
          ),
        );

        _isSending = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(
          milliseconds: 300,
        ),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    const quickQuestions = [
      'Which maize diseases can you identify?',
      'How can I prevent Common Rust?',
      'What are the symptoms of Gray Leaf Spot?',
      'How should I scan a maize leaf?',
    ];

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text(
          'Maize Assistant',
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length +
                    (_isSending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isSending &&
                      index == _messages.length) {
                    return const TypingIndicator();
                  }

                  return MessageBubble(
                    chatMessage: _messages[index],
                  );
                },
              ),
            ),

            SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: quickQuestions.length,
                separatorBuilder: (_, __) {
                  return const SizedBox(width: 8);
                },
                itemBuilder: (context, index) {
                  return ActionChip(
                    label: Text(
                      quickQuestions[index],
                    ),
                    onPressed: _isSending
                        ? null
                        : () {
                            _sendMessage(
                              quickMessage:
                                  quickQuestions[index],
                            );
                          },
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.fromLTRB(
                12,
                8,
                12,
                12,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: 0.06,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      enabled: !_isSending,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText:
                            'Ask about maize diseases...',
                        filled: true,
                        fillColor: AppTheme.bgLight,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _isSending
                        ? null
                        : () {
                            _sendMessage();
                          },
                    icon: const Icon(
                      Icons.send_rounded,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor:
                          AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          Colors.grey.shade400,
                    ),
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

class ChatMessage {
  final String message;
  final bool isUser;
  final bool isError;

  const ChatMessage({
    required this.message,
    required this.isUser,
    this.isError = false,
  });
}

class MessageBubble extends StatelessWidget {
  final ChatMessage chatMessage;

  const MessageBubble({
    super.key,
    required this.chatMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: chatMessage.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: chatMessage.isUser
              ? AppTheme.primaryGreen
              : chatMessage.isError
                  ? Colors.red.shade50
                  : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(
              chatMessage.isUser ? 18 : 4,
            ),
            bottomRight: Radius.circular(
              chatMessage.isUser ? 4 : 18,
            ),
          ),
          border: chatMessage.isError
              ? Border.all(
                  color: Colors.red.shade200,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.04,
              ),
              blurRadius: 7,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          chatMessage.message,
          style: TextStyle(
            color: chatMessage.isUser
                ? Colors.white
                : chatMessage.isError
                    ? Colors.red.shade800
                    : const Color(0xFF3D2B1F),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class TypingIndicator extends StatelessWidget {
  const TypingIndicator({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primaryGreen,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Maize Assistant is typing...',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}