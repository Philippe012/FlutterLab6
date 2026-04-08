import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:fcm_lab/firebase_options.dart';
import 'package:fcm_lab/providers/notification_provider.dart';
import 'package:fcm_lab/screens/home_screen.dart';
import 'package:fcm_lab/services/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationProvider(),
      child: MaterialApp(
        title: 'FCM Lab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1A2B4C),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        ),
        home: const HomeScreen(),
        builder: (context, child) {
          return _NotificationPopupWrapper(child: child!);
        },
      ),
    );
  }
}


class _NotificationPopupWrapper extends StatefulWidget {
  final Widget child;
  const _NotificationPopupWrapper({required this.child});

  @override
  State<_NotificationPopupWrapper> createState() =>
      _NotificationPopupWrapperState();
}

class _NotificationPopupWrapperState extends State<_NotificationPopupWrapper> {
  @override
  void initState() {
    super.initState();
    
    FCMService.messageStream.listen((message) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showNotificationDialog(context, message);
        }
      });
    });
  }

  void _showNotificationDialog(BuildContext context, RemoteMessage message) {
    if (!context.mounted) return;
    
    final title = message.notification?.title ?? 'New Notification';
    final body = message.notification?.body ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Dismiss'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('View in App'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}