import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:fcm_lab/services/fcm_service.dart';

class NotificationProvider extends ChangeNotifier {
  String? _deviceToken;
  String get deviceToken => _deviceToken ?? 'Fetching...';
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  final List<RemoteMessage> _receivedMessages = [];
  List<RemoteMessage> get receivedMessages => List.unmodifiable(_receivedMessages);

  NotificationProvider() {
    _init();
  }

  Future<void> _init() async {
    await FCMService.initialize();
    _deviceToken = await FCMService.getToken();
    _isLoading = false;
    notifyListeners();

    FCMService.messageStream.listen((message) {
      _receivedMessages.insert(0, message);
      notifyListeners();
    });
  }

  void clearHistory() {
    _receivedMessages.clear();
    notifyListeners();
  }
}