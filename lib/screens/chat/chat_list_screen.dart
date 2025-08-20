import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/chat.dart';
import '../../utils/constants.dart';
import '../../utils/theme.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadChats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: chatProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : chatProvider.error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: isSmallScreen ? 48 : 64,
                        color: AppTheme.errorColor,
                      ),
                      SizedBox(height: AppTheme.spacingM),
                      Text(
                        'Error loading chats',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      SizedBox(height: AppTheme.spacingS),
                      Text(
                        chatProvider.error,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppTheme.spacingL),
                      ElevatedButton(
                        onPressed: () {
                          chatProvider.loadChats();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : chatProvider.chats.isEmpty
                  ? Center(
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
                            'No chats yet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: AppTheme.spacingS),
                          Text(
                            'Start a new conversation to get help',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondaryColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: AppTheme.spacingXL),
                          ElevatedButton.icon(
                            onPressed: () => _showNewChatDialog(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Start New Chat'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Header with new chat button
                        Container(
                          padding: EdgeInsets.all(AppTheme.spacingM),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Your Conversations',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _showNewChatDialog(context),
                                icon: const Icon(Icons.add),
                                label: Text(
                                  isSmallScreen ? 'New' : 'New Chat',
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Chat list
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: isSmallScreen ? AppTheme.spacingS : AppTheme.spacingM,
                            ),
                            itemCount: chatProvider.chats.length,
                            itemBuilder: (context, index) {
                              final chat = chatProvider.chats[index];
                              return _ChatListItem(
                                chat: chat,
                                onTap: () {
                                  context.read<ChatProvider>().setCurrentChat(chat);
                                  context.go('/chat/${chat.id}');
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
    );
  }

  void _showNewChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _NewChatDialog(),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  final Chat chat;
  final VoidCallback onTap;

  const _ChatListItem({
    required this.chat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return Card(
      margin: EdgeInsets.only(
        bottom: AppTheme.spacingS,
        left: isSmallScreen ? 0 : AppTheme.spacingS,
        right: isSmallScreen ? 0 : AppTheme.spacingS,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(AppTheme.spacingM),
          child: Row(
            children: [
              // Avatar
              Container(
                width: isSmallScreen ? 48 : 56,
                height: isSmallScreen ? 48 : 56,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(isSmallScreen ? 24 : 28),
                ),
                child: Center(
                  child: Text(
                    chat.displayName.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmallScreen ? AppTheme.fontSizeL : AppTheme.fontSizeXL,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              SizedBox(width: AppTheme.spacingM),
              
              // Chat info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chat.displayName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingS,
                            vertical: AppTheme.spacingXS,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(chat.status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            chat.statusText,
                            style: TextStyle(
                              color: _getStatusColor(chat.status),
                              fontSize: AppTheme.fontSizeXS,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: AppTheme.spacingXS),
                    
                    if (chat.lastMessageObj != null) ...[
                      Text(
                        chat.lastMessageObj!.content,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: AppTheme.spacingXS),
                    ],
                    
                    Row(
                      children: [
                        if (chat.topic.isNotEmpty) ...[
                          Icon(
                            Icons.tag,
                            size: 12,
                            color: AppTheme.textSecondaryColor,
                          ),
                          SizedBox(width: AppTheme.spacingXS),
                          Expanded(
                            child: Text(
                              chat.topicDisplay,
                              style: TextStyle(
                                color: AppTheme.textSecondaryColor,
                                fontSize: AppTheme.fontSizeXS,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        
                        const Spacer(),
                        
                        Text(
                          _formatDate(chat.updatedAt),
                          style: TextStyle(
                            color: AppTheme.textSecondaryColor,
                            fontSize: AppTheme.fontSizeXS,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Unread indicator
              if (chat.hasUnreadMessages) ...[
                SizedBox(width: AppTheme.spacingS),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'closed':
        return Colors.grey;
      default:
        return AppTheme.primaryColor;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

class _NewChatDialog extends StatefulWidget {
  const _NewChatDialog();

  @override
  State<_NewChatDialog> createState() => _NewChatDialogState();
}

class _NewChatDialogState extends State<_NewChatDialog> {
  String? _selectedTopic;
  int _stressLevel = 5;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < AppTheme.mobileBreakpoint;

    return AlertDialog(
      title: Text(
        'Start New Chat',
        style: TextStyle(
          fontSize: isSmallScreen ? AppTheme.fontSizeL : AppTheme.fontSizeXL,
        ),
      ),
      content: SizedBox(
        width: isSmallScreen ? double.maxFinite : 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Topic',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppTheme.spacingS),
            DropdownButtonFormField<String>(
              value: _selectedTopic,
              decoration: const InputDecoration(
                labelText: 'Select a topic',
                border: OutlineInputBorder(),
              ),
              items: AppConstants.topics.map((topic) {
                return DropdownMenuItem(
                  value: topic,
                  child: Text(topic),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTopic = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a topic';
                }
                return null;
              },
            ),
            
            SizedBox(height: AppTheme.spacingL),
            
            Text(
              'Current Stress Level',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: AppTheme.spacingS),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Level: $_stressLevel'),
                Text(
                  _getStressLevelText(_stressLevel),
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Slider(
              value: _stressLevel.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _stressLevel = value.round();
                });
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Low'),
                Text('High'),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedTopic == null
              ? null
              : () async {
                  final chatProvider = context.read<ChatProvider>();
                  final success = await chatProvider.createChat(
                    topic: _selectedTopic!,
                    stressLevel: _stressLevel,
                  );
                  
                  if (success && mounted) {
                    Navigator.of(context).pop();
                    context.go('/chat/${chatProvider.currentChat?.id}');
                  }
                },
          child: const Text('Start Chat'),
        ),
      ],
    );
  }

  String _getStressLevelText(int level) {
    if (level <= 3) return 'Low';
    if (level <= 6) return 'Moderate';
    if (level <= 8) return 'High';
    return 'Very High';
  }
} 