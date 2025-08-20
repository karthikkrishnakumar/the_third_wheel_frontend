import 'package:flutter_test/flutter_test.dart';
import 'test_helpers/mock_connection_service.dart';

void main() {
  late MockConnectionService connectionService;

  setUp(() {
    connectionService = MockConnectionService();
  });

  test('initial connection state is false', () {
    expect(connectionService.isConnected, false);
  });

  test('setConnected updates the connection state', () {
    connectionService.setConnected(true);
    expect(connectionService.isConnected, true);
    
    connectionService.setConnected(false);
    expect(connectionService.isConnected, false);
  });

  test('setConnected notifies listeners when state changes', () {
    bool? isConnected;
    connectionService.addListener(() {
      isConnected = connectionService.isConnected;
    });

    // First change - should notify
    connectionService.setConnected(true);
    expect(isConnected, true);
    
    // Same value - should not notify
    isConnected = null;
    connectionService.setConnected(true);
    expect(isConnected, isNull);
  });
}
