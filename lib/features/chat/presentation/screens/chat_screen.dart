import 'package:flutter/material.dart';
import 'package:cropsec/app/theme/app_colors.dart';
import 'package:cropsec/app/theme/app_text_styles.dart';
import 'package:cropsec/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:cropsec/features/chat/presentation/widgets/scam_alert_banner.dart';

// import '../../../../app/theme/app_colors.dart';
// import '../../../../app/theme/app_text_styles.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> chatData;

  const ChatScreen({super.key, required this.chatData});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showScamAlert = false;

  List<Map<String, dynamic>> messages = [
    {
      'id': '1',
      'sender': 'farmer',
      'text': 'Hello! I have fresh organic tomatoes available.',
      'time': '10:30 AM',
      'scamRisk': 'low',
    },
    {
      'id': '2',
      'sender': 'business',
      'text': 'Great! What\'s your price per kg?',
      'time': '10:31 AM',
      'scamRisk': 'low',
    },
    {
      'id': '3',
      'sender': 'farmer',
      'text': '₹45 per kg for bulk orders.',
      'time': '10:32 AM',
      'scamRisk': 'low',
    },
    {
      'id': '4',
      'sender': 'business',
      'text': 'That sounds good. Can you send me your bank details for direct transfer?',
      'time': '10:33 AM',
      'scamRisk': 'high',
      'scamType': 'Payment Outside Platform',
      'scamScore': 85,
    },
    {
      'id': '5',
      'sender': 'system',
      'text': '⚠️ AI detected potential payment scam. Please use platform payment methods only.',
      'time': '10:33 AM',
      'type': 'warning',
    },
    {
      'id': '6',
      'sender': 'farmer',
      'text': 'I prefer using the platform payment for security. It protects both of us.',
      'time': '10:34 AM',
      'scamRisk': 'low',
    },
  ];

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'sender': 'business',
      'text': _messageController.text,
      'time': 'Now',
      'scamRisk': 'low',
    };

    setState(() {
      messages.add(newMessage);
      _messageController.clear();
      _isTyping = false;

      // Simulate AI scam detection
      if (_messageController.text.toLowerCase().contains('bank') ||
          _messageController.text.toLowerCase().contains('transfer')) {
        _showScamAlert = true;

        Future.delayed(const Duration(seconds: 1), () {
          final warningMessage = {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'sender': 'system',
            'text': '⚠️ Warning: Avoid sharing bank details. Use platform payment for security.',
            'time': 'Now',
            'type': 'warning',
          };

          setState(() {
            messages.add(warningMessage);
          });
        });
      }
    });

    _scrollToBottom();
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.chatData['farmerName'] ?? 'Farmer',
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              widget.chatData['farmName'] ?? 'Farm',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.security),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Chat Security Analysis'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('This chat has been analyzed for security:'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text('No payment requests outside platform'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text('No personal information requests'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.warning, color: Colors.orange),
                          const SizedBox(width: 8),
                          const Text('1 suspicious message detected'),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showScamAlert) ...[
            ScamAlertBanner(
              message: 'Potential scam detected in conversation',
              onClose: () {
                setState(() => _showScamAlert = false);
              },
            ),
          ],
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return ChatBubble(
                  message: message,
                  isMe: message['sender'] == 'business',
                  onRiskTap: () {
                    if (message['scamRisk'] == 'high') {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Scam Analysis'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Message flagged as: ${message['scamType']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              const Text('Risk Indicators:'),
                              const SizedBox(height: 8),
                              const Text('• Request for payment outside platform'),
                              const Text('• Avoidance of secure payment methods'),
                              const Text('• Pressure to share sensitive information'),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                // Report scam
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.danger,
                              ),
                              child: const Text('Report'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    onChanged: (value) {
                      setState(() => _isTyping = value.isNotEmpty);
                    },
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      suffixIcon: _isTyping
                          ? IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _sendMessage,
                        color: AppColors.primary,
                      )
                          : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.photo_camera),
                            onPressed: () {},
                            color: AppColors.textSecondary,
                          ),
                          IconButton(
                            icon: const Icon(Icons.attach_file),
                            onPressed: () {},
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}