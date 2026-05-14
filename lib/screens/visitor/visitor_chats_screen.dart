import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marhababik360/theme.dart';
import 'package:marhababik360/providers/chat_provider.dart';
import 'package:marhababik360/providers/auth_provider.dart';
import 'package:marhababik360/screens/visitor/chat_screen.dart';

class VisitorChatsScreen extends StatelessWidget {
  const VisitorChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final currentUserId = authProvider.currentUser?.id ?? '';
    final conversations = chatProvider.getUserConversations(currentUserId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Chats', style: context.textStyles.titleLarge?.bold),
        centerTitle: false,
      ),
      body: conversations.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'No conversations yet',
              style: context.textStyles.titleMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'Start chatting with service providers',
              style: context.textStyles.bodyMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: AppSpacing.paddingMd,
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          final otherUserId = conversations[index];
          final otherUser = authProvider.getUserById(otherUserId);
          final messages = chatProvider.getConversation(currentUserId, otherUserId);
          final lastMessage = messages.isNotEmpty ? messages.last : null;

          return _ChatListItem(
            userName: otherUser?.fullName ?? 'User',
            lastMessage: lastMessage?.text ?? 'No messages',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  receiverId: otherUserId,
                  receiverName: otherUser?.fullName ?? 'User',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  final String userName;
  final String lastMessage;
  final VoidCallback onTap;

  const _ChatListItem({
    required this.userName,
    required this.lastMessage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              child: Text(
                userName[0].toUpperCase(),
                style: context.textStyles.titleLarge?.semiBold.withColor(Theme.of(context).colorScheme.primary),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(userName, style: context.textStyles.titleMedium?.semiBold),
                  const SizedBox(height: 4),
                  Text(
                    lastMessage,
                    style: context.textStyles.bodyMedium?.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
