import 'package:flutter/material.dart';

import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../models/disease_model.dart';

class ChatScreen extends StatefulWidget {
  final DiseaseInfo? disease;
  final double? confidence;

  const ChatScreen({
    super.key,
    this.disease,
    this.confidence,
  });

  @override
  State<ChatScreen> createState() =>
      _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];

  bool _isSending = false;

 List<String> get _quickQuestions {
    if (widget.disease != null) {
      return [
        'What are the symptoms?',
        'What treatment should I use?',
        'How can I prevent it?',
        'How severe is it?',
      ];
    }

    return [
      'How do I prevent Common Rust?',
      'Signs of Gray Leaf Spot?',
      'How do I treat leaf blight?',
      'How should I scan a leaf?',
    ];
  }

  @override
  void initState() {
    super.initState();

    final hasContext = widget.disease != null;


    _messages.add(
      ChatMessage(
        message: hasContext
          ? 'I have your scan result. Ask me about '
              'its symptoms, treatment, prevention, '
              'causes, or severity.'
          : 'Hello! I am your AI maize specialist. '
              'Ask me about maize diseases, symptoms, '
              'treatment, prevention, or scanning.',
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

  Future<void> _sendMessage({String? quickMessage}) async {
    if (_isSending) return;

    final message = (quickMessage ?? _messageController.text).trim();

    if (message.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _messages.add(ChatMessage(message: message, isUser: true));

      _messageController.clear();
      _isSending = true;
    });

    _scrollToBottom();

    try {
      final response = await ChatService.sendMessage(
      message: message,
      diseaseContext: widget.disease == null
          ? null
          : {
              'disease_name': widget.disease!.name,
              'severity': widget.disease!.severity,
              'symptoms': widget.disease!.symptoms,
              'causes': widget.disease!.causes,
              'treatment': widget.disease!.treatment,
              'prevention': widget.disease!.prevention,
              'confidence': widget.confidence,
            },
);

      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage(message: response, isUser: false));

        _isSending = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          ChatMessage(
            message: error.toString().replaceFirst('Exception: ', ''),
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
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F4),

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                itemCount: _messages.length + (_isSending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isSending && index == _messages.length) {
                    return const _TypingIndicator();
                  }

                  return _ChatBubble(message: _messages[index]);
                },
              ),
            ),

            _buildQuickQuestions(),

            const SizedBox(height: 8),

            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: const BoxDecoration(
        // color: Color(0xFF123D2C),
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),

          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI ASSISTANT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF74C69D),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online • Maize Specialist',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'About Assistant',
            onPressed: _showAssistantInfo,
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickQuestions() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: _quickQuestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ActionChip(
            avatar: Icon(
              index.isEven ? Icons.eco_rounded : Icons.help_outline_rounded,
              color: AppTheme.primaryGreen,
              size: 16,
            ),
            label: Text(
              _quickQuestions[index],
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.white,
            side: BorderSide(
              color: AppTheme.primaryGreen.withValues(alpha: 0.18),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onPressed: _isSending
                ? null
                : () {
                    _sendMessage(quickMessage: _quickQuestions[index]);
                  },
          );
        },
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: TextField(
                controller: _messageController,
                enabled: !_isSending,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  if (!_isSending) {
                    _sendMessage();
                  }
                },
                decoration: const InputDecoration(
                  hintText: 'Ask about maize diseases...',
                  border: InputBorder.none,
                  prefixIcon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Colors.grey,
                    size: 19,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              onPressed: _isSending
                  ? null
                  : () {
                      _sendMessage();
                    },
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade400,
              ),
              icon: const Icon(Icons.send_rounded, size: 21),
            ),
          ),
        ],
      ),
    );
  }

  void _showAssistantInfo() {
    showDialog<void>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.smart_toy_rounded, color: AppTheme.primaryGreen),
              SizedBox(width: 10),
              Text('Maize Assistant'),
            ],
          ),
          content: const Text(
            'The Maize Assistant provides '
            'information about maize diseases, '
            'symptoms, treatment, prevention, '
            'and scanning guidance.\n\n'
            'Recommendations are general guidance. '
            'For severe field conditions, consult '
            'an agricultural expert.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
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

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            _assistantAvatar(),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.73,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? const Color(0xFF2D8F78)
                    : message.isError
                    ? Colors.red.shade50
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 18),
                ),
                border: message.isError
                    ? Border.all(color: Colors.red.shade200)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                message.message,
                style: TextStyle(
                  color: message.isUser
                      ? Colors.white
                      : message.isError
                      ? Colors.red.shade800
                      : const Color(0xFF34443A),
                  fontSize: 13.5,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          if (message.isUser) ...[const SizedBox(width: 8), _userAvatar()],
        ],
      ),
    );
  }

  Widget _assistantAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: AppTheme.primaryGreen,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.smart_toy_rounded, size: 17, color: Colors.white),
    );
  }

  Widget _userAvatar() {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: AppTheme.primaryGreen,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person_rounded, size: 17, color: Colors.white),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppTheme.primaryGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              size: 17,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                SizedBox(width: 9),
                Text(
                  'Thinking...',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
