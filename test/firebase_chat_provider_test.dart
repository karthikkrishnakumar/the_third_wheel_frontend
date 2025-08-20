import 'package:flutter_test/flutter_test.dart';
import 'package:the_third_wheel_frontend/models/message.dart';
import 'test_helpers/mock_firebase_chat_provider.dart';

void main() {
  late MockFirebaseChatProvider chatProvider;
  const testChatRoomId = 'test-room-1';
  const testUserId = 'user1';
  const testMessageText = 'Hello, world!';

  setUp(() {
    chatProvider = MockFirebaseChatProvider();
  });

  test('initial chat provider has no messages', () {
    expect(chatProvider.getMessages(testChatRoomId), emits(equals([])));
  });

  test('sendMessage adds message to chat room', () async {
    // Send a message
    await chatProvider.sendMessage(
      chatRoomId: testChatRoomId,
      senderId: testUserId,
      content: testMessageText,
    );

    // Verify the message was added
    final messages = await chatProvider.getMessages(testChatRoomId).first;
    expect(messages.length, 1);
    expect(messages[0].content, testMessageText);
    expect(messages[0].senderId, testUserId);
  });

  test('typing status updates correctly', () {
    // Initially not typing
    expect(chatProvider.isTyping(testChatRoomId, testUserId), false);

    // Set typing to true
    chatProvider.setTypingStatus(testChatRoomId, testUserId, true);
    expect(chatProvider.isTyping(testChatRoomId, testUserId), true);

    // Set typing to false
    chatProvider.setTypingStatus(testChatRoomId, testUserId, false);
    expect(chatProvider.isTyping(testChatRoomId, testUserId), false);
  });

  test('presence status updates correctly', () {
    // Initially not online
    expect(chatProvider.isUserOnline(testUserId), false);

    // Set online
    chatProvider.setPresence(testUserId, true);
    expect(chatProvider.isUserOnline(testUserId), true);

    // Set offline
    chatProvider.setPresence(testUserId, false);
    expect(chatProvider.isUserOnline(testUserId), false);
  });

  test('getChatRooms returns only rooms with user as participant', () async {
    // Get chat rooms for test user
    final rooms = await chatProvider.getChatRooms(testUserId);
    
    // Should return both test rooms since user1 is in both
    expect(rooms.length, 2);
    expect(rooms[0].participants.contains(testUserId), true);
    expect(rooms[1].participants.contains(testUserId), true);
    
    // Test with a different user
    final otherUserRooms = await chatProvider.getChatRooms('user3');
    expect(otherUserRooms.length, 1);
    expect(otherUserRooms[0].id, '2'); // Only in room 2
  });

  test('messages are ordered by timestamp', () async {
    // Add test messages out of order
    final message1 = Message(
      id: '1',
      senderId: testUserId,
      senderName: 'Test User',
      senderType: 'user',
      content: 'First message',
      messageType: 'text',
      isRead: false,
      createdAt: DateTime(2023, 1, 1),
      updatedAt: DateTime(2023, 1, 1),
    );
    
    final message2 = Message(
      id: '2',
      senderId: 'user2',
      senderName: 'Test User 2',
      senderType: 'user',
      content: 'Second message',
      messageType: 'text',
      isRead: false,
      createdAt: DateTime(2023, 1, 2),
      updatedAt: DateTime(2023, 1, 2),
    );
    
    // Add messages out of order
    chatProvider.addMockMessages(testChatRoomId, [message2, message1]);
    
    // Get messages - they should already be sorted by timestamp in the mock
    final messages = await chatProvider.getMessages(testChatRoomId).first;
    
    // Verify they come back in correct order
    expect(messages.length, 2);
    expect(messages[0].id, '1'); // First message should be first
    expect(messages[1].id, '2'); // Second message should be second
  });
}
