import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:near_u/services/auth_service.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Generate a consistent chat ID for two users
  String getChatId(String userA, String userB) {
    return userA.hashCode <= userB.hashCode
        ? '${userA}_$userB'
        : '${userB}_$userA';
  }

  // Send a message
  Future<void> sendMessage({
    required String receiverId,
    required String content,
    String type = 'text',
  }) async {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) return;

    final chatId = getChatId(currentUser.uid, receiverId);
    final timestamp = DateTime.now();

    // 1. Add message to subcollection
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderId': currentUser.uid,
      'receiverId': receiverId,
      'content': content,
      'type': type,
      'timestamp': timestamp,
      'read': false,
    });

    // 2. Update chat metadata (for listing chats)
    final chatData = {
      'lastMessage': content,
      'lastMessageTime': timestamp,
      'users': [currentUser.uid, receiverId],
      'userIDs': {
        currentUser.uid: true,
        receiverId: true,
      },
      'unreadCounts.$receiverId': FieldValue.increment(1),
    };

    await _firestore.collection('chats').doc(chatId).set(
          chatData,
          SetOptions(merge: true),
        );
  }

  // Stream of messages for a specific chat
  Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Stream of chats for the current user
  Stream<QuerySnapshot> getUserChats() {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('chats')
        .where('users', arrayContains: currentUser.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }
  
  // Mark messages as read
  Future<void> markChatAsRead(String chatId) async {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) return;

    await _firestore.collection('chats').doc(chatId).set(
      {
        'unreadCounts': {currentUser.uid: 0}
      },
      SetOptions(merge: true),
    );
  }

  // Stream of total unread messages count for the current user
  Stream<int> getUnreadCount() {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) return Stream.value(0);

    return _firestore
        .collection('chats')
        .where('users', arrayContains: currentUser.uid)
        .snapshots()
        .map((snapshot) {
      int total = 0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final unreadCounts = data['unreadCounts'] as Map<String, dynamic>?;
        if (unreadCounts != null) {
          final count = (unreadCounts[currentUser.uid] as num? ?? 0).toInt();
          // debugPrint('Chat ${doc.id}: unread for me (${currentUser.uid}) = $count'); // Debug
          total += count;
        }
      }
      return total;
    });
  }
}
