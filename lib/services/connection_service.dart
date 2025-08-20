import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class ConnectionService with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('.info/connected');
  bool _isConnected = false;
  StreamSubscription? _connectionSubscription;

  bool get isConnected => _isConnected;

  ConnectionService() {
    _setupConnectionListener();
  }

  void _setupConnectionListener() {
    _connectionSubscription = _databaseRef.onValue.listen((event) {
      final connected = event.snapshot.value as bool? ?? false;
      if (connected != _isConnected) {
        _isConnected = connected;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _connectionSubscription?.cancel();
    super.dispose();
  }
}
