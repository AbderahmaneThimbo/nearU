import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();
  int _lastUnreadCount = 0;

  ChatProvider() {
    // Listen for new messages to trigger notifications
    getUnreadCount().listen((count) {
      if (count > _lastUnreadCount) {
        NotificationService().showNotification(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: 'Nouveau message',
          body: 'Vous avez de nouveaux messages non lus',
        );
      }
      _lastUnreadCount = count;
    });
  }

  // Stream of chats for the current user
  Stream<QuerySnapshot> getUserChats() {
    return _chatService.getUserChats();
  }

  // Stream of messages for a specific chat
  Stream<QuerySnapshot> getMessages(String chatId) {
    return _chatService.getMessages(chatId);
  }

  // Stream of unread count
  Stream<int> getUnreadCount() {
    return _chatService.getUnreadCount();
  }

  // Send a message
  Future<void> sendMessage({
    required String receiverId,
    required String content,
    String type = 'text',
  }) async {
    await _chatService.sendMessage(
      receiverId: receiverId,
      content: content,
      type: type,
    );
  }

  // Mark chat as read
  Future<void> markChatAsRead(String chatId) async {
    await _chatService.markChatAsRead(chatId);
  }

  // Helper to get chat ID
  String getChatId(String receiverId) {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) return '';
    return _chatService.getChatId(currentUser.uid, receiverId);
  }
}
