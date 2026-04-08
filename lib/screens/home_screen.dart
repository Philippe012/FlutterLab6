import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fcm_lab/providers/notification_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('FCM Lab', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF1A2B4C),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1A2B4C)),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF1A2B4C)));
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTokenCard(context, provider.deviceToken),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Received Notifications',
                        style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A2B4C))),
                    if (provider.receivedMessages.isNotEmpty)
                      TextButton.icon(
                        onPressed: provider.clearHistory,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Clear', style: TextStyle(color: Colors.redAccent)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: provider.receivedMessages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.notifications_none,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text('No notifications yet',
                                  style: GoogleFonts.inter(
                                      color: Colors.grey[600], fontSize: 16)),
                              const SizedBox(height: 8),
                              Text('Send a test message from Firebase Console',
                                  style: GoogleFonts.inter(
                                      color: Colors.grey[500], fontSize: 13)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: provider.receivedMessages.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _NotificationCard(
                                provider.receivedMessages[index]);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTokenCard(BuildContext context, String token) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Device Token',
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700])),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  token,
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 11, color: const Color(0xFF2D3748)),
                  textAlign: TextAlign.justify,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, color: Color(0xFF1A2B4C)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: token));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Token copied')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final RemoteMessage message;
  const _NotificationCard(this.message);

  @override
  Widget build(BuildContext context) {
    final title = message.notification?.title ?? 'No Title';
    final body = message.notification?.body ?? 'No body content';
    final time = message.sentTime != null
        ? '${message.sentTime!.hour.toString().padLeft(2, '0')}:${message.sentTime!.minute.toString().padLeft(2, '0')}'
        : 'Just now';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              Text(time, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700])),
        ],
      ),
    );
  }
}