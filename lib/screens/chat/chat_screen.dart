import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/firebase_service.dart';
import '../../models/chat.dart';
import '../../models/message.dart';
import '../../utils/theme.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isTyping = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChat();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadChat() async {
    final chatProvider = context.read<ChatProvider>();
    final firebaseService = context.read<FirebaseService>();
    
    // Load chat data
    final success = await chatProvider.loadChat(widget.chatId);
    
    if (success && mounted) {
      final chat = chatProvider.currentChat;
      if (chat != null) {
        // Join Firebase chat room
        await firebaseService.joinChat(widget.chatId);
        
        // Mark messages as read
        await firebaseService.markMessagesAsRead(widget.chatId);
        
        // Scroll to bottom
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final firebaseService = context.read<FirebaseService>();

    // Clear input
    _messageController.clear();

    // Stop typing
    _stopTyping();

    // Send via Firebase
    await firebaseService.sendMessage(message, widget.chatId);

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _onMessageChanged(String text) {
    final firebaseService = context.read<FirebaseService>();
    
    if (text.isNotEmpty && !_isTyping) {
      setState(() => _isTyping = true);
      firebaseService.startTyping(widget.chatId);
    } else if (text.isEmpty && _isTyping) {
      _stopTyping();
    }
  }

  void _stopTyping() {
    final firebaseService = context.read<FirebaseService>();
    
    if (_isTyping) {
      setState(() => _isTyping = false);
      firebaseService.stopTyping(widget.chatId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: Consumer<ChatProvider>(
          builder: (context, chatProvider, child) {
            final chat = chatProvider.currentChat;
            if (chat == null) return const Text('Chat');
            
            return Row(
              children: [
                Container(
                  width: isSmallScreen ? 32 : 40,
                  height: isSmallScreen ? 32 : 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
                  ),
                  child: Center(
                    child: Text(
                      chat.employee.initials,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallScreen ? AppTheme.fontSizeS : AppTheme.fontSizeM,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppTheme.spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chat.employee.displayName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        chat.topicDisplay,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Consumer<ChatProvider>(
            builder: (context, chatProvider, child) {
              final chat = chatProvider.currentChat;
              if (chat == null) return const SizedBox.shrink();
              
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  switch (value) {
                    case 'status':
                      _showStatusDialog(context, chat);
                      break;
                    case 'rate':
                      _showRatingDialog(context, chat);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'status',
                    child: Row(
                      children: [
                        Icon(Icons.info_outline),
                        SizedBox(width: 8),
                        Text('Chat Status'),
                      ],
                    ),
                  ),
                  if (chat.rating == null)
                    const PopupMenuItem(
                      value: 'rate',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline),
                          SizedBox(width: 8),
                          Text('Rate Chat'),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer2<ChatProvider, FirebaseService>(
        builder: (context, chatProvider, firebaseService, child) {
          if (chatProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final chat = chatProvider.currentChat;
          if (chat == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: isSmallScreen ? 64 : 80,
                    color: AppTheme.textSecondaryColor,
                  ),
                  SizedBox(height: AppTheme.spacingL),
                  Text(
                    'Chat not found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: AppTheme.spacingS),
                  Text(
                    'The chat you\'re looking for doesn\'t exist',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Chat status banner
              if (chat.status != 'active')
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingM,
                    vertical: AppTheme.spacingS,
                  ),
                  color: chat.status == 'paused' 
                      ? AppTheme.warningColor.withOpacity(0.1)
                      : AppTheme.errorColor.withOpacity(0.1),
                  child: Row(
                    children: [
                      Icon(
                        chat.status == 'paused' ? Icons.pause : Icons.block,
                        color: chat.status == 'paused' 
                            ? AppTheme.warningColor 
                            : AppTheme.errorColor,
                        size: 16,
                      ),
                      SizedBox(width: AppTheme.spacingS),
                      Expanded(
                        child: Text(
                          'Chat is ${chat.status}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: chat.status == 'paused' 
                                ? AppTheme.warningColor 
                                : AppTheme.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Messages
              Expanded(
                child: StreamBuilder<List<Message>>(
                  stream: firebaseService.messageStream.map((_) => firebaseService.messages),
                  builder: (context, snapshot) {
                    final messages = firebaseService.messages;
                    
                    return ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.all(AppTheme.spacingM),
                      itemCount: messages.length + 1, // +1 for typing indicator
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          // Typing indicator
                          return Consumer<FirebaseService>(
                            builder: (context, firebaseService, child) {
                              final typingUsers = firebaseService.typingUsers;
                              if (typingUsers.isEmpty) return const SizedBox.shrink();
                              
                              return Padding(
                                padding: EdgeInsets.only(top: AppTheme.spacingS),
                                child: Row(
                                  children: [
                                    Container(
                                      width: isSmallScreen ? 32 : 40,
                                      height: isSmallScreen ? 32 : 40,
                                      decoration: BoxDecoration(
                                        color: AppTheme.textSecondaryColor,
                                        borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
                                      ),
                                      child: Center(
                                        child: Text(
                                          chat.employee.initials,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: isSmallScreen ? AppTheme.fontSizeXS : AppTheme.fontSizeS,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: AppTheme.spacingS),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppTheme.spacingM,
                                        vertical: AppTheme.spacingS,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.messageBackground,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildTypingDot(0),
                                          SizedBox(width: AppTheme.spacingXS),
                                          _buildTypingDot(1),
                                          SizedBox(width: AppTheme.spacingXS),
                                          _buildTypingDot(2),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }

                        final message = messages[index];
                        final isMyMessage = message.senderId == 
                            context.read<AuthProvider>().user?.id;

                        return _MessageBubble(
                          message: message,
                          isMyMessage: isMyMessage,
                        );
                      },
                    );
                  },
                ),
              ),

              // Message input
              Container(
                padding: EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.dividerColor,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                            vertical: AppTheme.spacingS,
                          ),
                          filled: true,
                          fillColor: AppTheme.surfaceColor,
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onChanged: _onMessageChanged,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    SizedBox(width: AppTheme.spacingS),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: IconButton(
                        onPressed: _sendMessage,
                        icon: const Icon(Icons.send),
                        color: Colors.white,
                        iconSize: isSmallScreen ? 20 : 24,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppTheme.typingIndicatorColor,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  void _showStatusDialog(BuildContext context, Chat chat) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Chat Status',
          style: TextStyle(
            fontSize: isSmallScreen ? AppTheme.fontSizeL : AppTheme.fontSizeXL,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current status: ${chat.statusText}'),
            SizedBox(height: AppTheme.spacingM),
            Text('Topic: ${chat.topicDisplay}'),
            Text('Stress Level: ${chat.stressLevel}'),
            if (chat.rating != null) ...[
              SizedBox(height: AppTheme.spacingS),
              Row(
                children: [
                  const Text('Rating: '),
                  ...List.generate(5, (index) => Icon(
                    index < chat.rating! ? Icons.star : Icons.star_border,
                    color: AppTheme.warningColor,
                    size: 16,
                  )),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context, Chat chat) {
    int rating = 0;
    final feedbackController = TextEditingController();
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'Rate Your Experience',
            style: TextStyle(
              fontSize: isSmallScreen ? AppTheme.fontSizeL : AppTheme.fontSizeXL,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('How would you rate this conversation?'),
              SizedBox(height: AppTheme.spacingL),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => IconButton(
                  icon: Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: AppTheme.warningColor,
                    size: isSmallScreen ? 24 : 32,
                  ),
                  onPressed: () => setState(() => rating = index + 1),
                )),
              ),
              SizedBox(height: AppTheme.spacingL),
              TextField(
                controller: feedbackController,
                decoration: const InputDecoration(
                  labelText: 'Feedback (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: rating > 0 ? () {
                // TODO: Implement rating submission
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Thank you for your feedback!'),
                    backgroundColor: AppTheme.accentColor,
                  ),
                );
              } : null,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMyMessage;

  const _MessageBubble({
    required this.message,
    required this.isMyMessage,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return Padding(
      padding: EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        mainAxisAlignment: isMyMessage 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMyMessage) ...[
            Container(
              width: isSmallScreen ? 32 : 40,
              height: isSmallScreen ? 32 : 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
              ),
              child: Center(
                child: Text(
                  message.senderName.split(' ').map((n) => n[0]).join('').toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmallScreen ? AppTheme.fontSizeXS : AppTheme.fontSizeS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: AppTheme.spacingS),
          ],
          
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppTheme.spacingM,
                vertical: AppTheme.spacingS,
              ),
              decoration: BoxDecoration(
                color: isMyMessage 
                    ? AppTheme.myMessageBackground.withOpacity(0.9)
                    : AppTheme.messageBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMyMessage)
                    Text(
                      message.senderName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  Text(
                    message.content,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: AppTheme.spacingXS),
                  Text(
                    _formatTime(message.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryColor,
                      fontSize: AppTheme.fontSizeXS,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          if (isMyMessage) ...[
            SizedBox(width: AppTheme.spacingS),
            Container(
              width: isSmallScreen ? 32 : 40,
              height: isSmallScreen ? 32 : 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
              ),
              child: Center(
                child: Text(
                  message.senderName.split(' ').map((n) => n[0]).join('').toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmallScreen ? AppTheme.fontSizeXS : AppTheme.fontSizeS,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
} 