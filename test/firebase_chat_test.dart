import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:the_third_wheel_frontend/providers/firebase_chat_provider.dart';
import 'package:the_third_wheel_frontend/services/chat_service.dart';

// Mock classes
class MockDatabaseReference extends Mock implements DatabaseReference {}
class MockDatabaseEvent extends Mock implements DatabaseEvent {}
class MockDataSnapshot extends Mock implements DataSnapshot {}
class MockDatabaseService extends Mock implements DatabaseService {}

@GenerateMocks([
  DatabaseReference,
  DatabaseEvent,
  DataSnapshot,
  DatabaseService,
])
void main() {
  late FirebaseChatProvider chatProvider;
  late MockDatabaseService mockDatabaseService;
  late MockDatabaseReference mockChatsRef;
  late MockDatabaseReference mockMessagesRef;
  late MockDatabaseReference mockTypingRef;
  late MockDatabaseReference mockPresenceRef;

  setUp(() {
    mockDatabaseService = MockDatabaseService();
    mockChatsRef = MockDatabaseReference();
    mockMessagesRef = MockDatabaseReference();
    mockTypingRef = MockDatabaseReference();
    mockPresenceRef = MockDatabaseReference();

    // Setup mock returns
    when(mockDatabaseService.ref('chats')).thenReturn(mockChatsRef);
    when(mockChatsRef.child(any)).thenReturn(mockMessagesRef);
    when(mockMessagesRef.child('typing')).thenReturn(mockTypingRef);
    when(mockMessagesRef.child('presence')).thenReturn(mockPresenceRef);

    chatProvider = FirebaseChatProvider();
    // Inject mock service
    chatProvider.databaseService = mockDatabaseService;
  });

  group('FirebaseChatProvider Tests', () {
    test('initializeChatRoom sets up message listener', () async {
      // Arrange
      final mockEvent = MockDatabaseEvent();
      final mockSnapshot = MockDataSnapshot();
      
      when(mockMessagesRef.onValue).thenAnswer((_) => Stream.value(mockEvent));
      when(mockEvent.snapshot).thenReturn(mockSnapshot);
      when(mockSnapshot.value).thenReturn({
        'message1': {
          'content': 'Hello',
          'senderId': 'user1',
          'timestamp': ServerValue.timestamp,
        }
      });

      // Act
      chatProvider.initializeChatRoom('testChat');
      
      // Wait for the stream to emit
      await Future.delayed(Duration.zero);

      // Assert
      verify(mockMessagesRef.onValue).called(1);
      expect(chatProvider.messages.isNotEmpty, true);
    });

    test('sendMessage sends message to Firebase', () async {
      // Arrange
      when(mockMessagesRef.push()).thenReturn(mockMessagesRef);
      when(mockMessagesRef.set(any)).thenAnswer((_) => Future.value());

      // Act
      await chatProvider.sendMessage(
        'Hello',
        'Test User',
        'user',
      );

      // Assert
      verify(mockMessagesRef.push()).called(1);
      verify(mockMessagesRef.set(any)).called(1);
    });

    test('updateTypingStatus updates typing status', () async {
      // Arrange
      when(mockTypingRef.child('user1')).thenReturn(mockTypingRef);
      when(mockTypingRef.set(any)).thenAnswer((_) => Future.value());

      // Act
      await chatProvider.updateTypingStatus(true, 'user1');

      // Assert
      verify(mockTypingRef.set(any)).called(1);
    });
  });
}
