import 'package:flutter/material.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/notification_model.dart';
import 'package:pbm_projek/utils/user_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String _filter = 'belum_dibaca';
  static const Color _primaryGreen = Color(0xFF2D6A2D);

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final userId = UserHelper.userId;
      if (userId == null) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User belum login'), backgroundColor: Colors.red),
          );
        }
        return;
      }
      final notifications = await _firestoreService.getNotifications(userId);
      if (mounted) {
        setState(() {
          _notifications = notifications;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal load notifikasi: $e')),
        );
      }
    }
  }

  Future<String> _getPhoneNumber(String userId) async {
    try {
      final userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userData.exists) {
        final data = userData.data()!;
        return data['phone'] ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  Future<void> _handleAction(NotificationModel notification) async {
    if (notification.type == 'exchange_request') {
      _showRequestActionDialog(notification);
    } else if (notification.type == 'approved') {
      _openWhatsAppWithPost(notification);
    }
    await _firestoreService.markNotificationAsRead(notification.id!);
    _loadNotifications();
  }

  void _showRequestActionDialog(NotificationModel notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Permintaan Tukar'),
        content: const Text('Apa yang ingin Anda lakukan?'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _firestoreService.updateRequestStatus(
                notification.data['requestId'], 'rejected',
              );
              _loadNotifications();
            },
            child: const Text('Tolak', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _firestoreService.updateRequestStatus(
                notification.data['requestId'], 'approved',
              );
              _loadNotifications();
            },
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWhatsAppWithPost(NotificationModel notification) async {
    try {
      final postId = notification.data['postId'] as String?;
      if (postId != null) {
        final postDoc = await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .get();
        if (postDoc.exists) {
          final postData = postDoc.data()!;
          final ownerUserId = postData['userId'] as String;
          final phoneNumber = await _getPhoneNumber(ownerUserId);
          if (phoneNumber.isNotEmpty) {
            _openWhatsApp(phoneNumber);
            return;
          }
        }
      }
    } catch (e) {
      print('Error: $e');
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp tidak tersedia')),
      );
    }
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    if (phoneNumber.startsWith('0')) {
      phoneNumber = '62' + phoneNumber.substring(1);
    }
    final url = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka WhatsApp')),
        );
      }
    }
  }

  Future<void> _deleteNotification(String notificationId) async {
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(notificationId)
          .delete();
      _loadNotifications();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal hapus: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'exchange_request': return const Color(0xFFE8F5E8);
      case 'approved': return const Color(0xFFE8F5E8);
      case 'rejected': return const Color(0xFFFFF3CD);
      default: return const Color(0xFFF5F5F5);
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'exchange_request': return Icons.swap_horiz;
      case 'approved': return Icons.check_circle;
      case 'rejected': return Icons.cancel;
      default: return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(color: _primaryGreen, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: _primaryGreen),
            onPressed: () {
              // Delete all read notifications
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = 'belum_dibaca'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: _filter == 'belum_dibaca' ? _primaryGreen : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _primaryGreen, width: 2),
                        boxShadow: _filter == 'belum_dibaca'
                            ? [BoxShadow(color: _primaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Belum Dibaca',
                            style: TextStyle(
                              color: _filter == 'belum_dibaca' ? Colors.white : _primaryGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: _filter == 'belum_dibaca' ? Colors.white : _primaryGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_notifications.where((n) => !n.isRead).length}',
                              style: TextStyle(
                                color: _filter == 'belum_dibaca' ? _primaryGreen : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = 'semua'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: _filter == 'semua' ? _primaryGreen : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _primaryGreen, width: 2),
                        boxShadow: _filter == 'semua'
                            ? [BoxShadow(color: _primaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: Text(
                        'Semua',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _filter == 'semua' ? Colors.white : _primaryGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none, size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text('Belum ada notifikasi', style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final notification = _notifications[index];
                          return _buildNotificationItem(notification);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    final isUnread = !notification.isRead;
    final bgColor = _getNotificationColor(notification.type);
    final icon = _getNotificationIcon(notification.type);
    return Dismissible(
      key: Key(notification.id!),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteNotification(notification.id!),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: isUnread ? Border.all(color: _primaryGreen, width: 2) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _primaryGreen.withOpacity(0.1),
                  child: Icon(icon, color: _primaryGreen, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(notification.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(notification.message, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                    ],
                  ),
                ),
                Text(_formatTime(notification.createdAt), style: TextStyle(color: Colors.grey[600], fontSize: 11)),
              ],
            ),
            if (notification.type == 'exchange_request') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await _firestoreService.updateRequestStatus(notification.data['requestId'], 'rejected');
                        _loadNotifications();
                      },
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _firestoreService.updateRequestStatus(notification.data['requestId'], 'approved');
                        _loadNotifications();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: _primaryGreen, foregroundColor: Colors.white),
                      child: const Text('Setujui'),
                    ),
                  ),
                ],
              ),
            ] else if (notification.type == 'approved') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openWhatsAppWithPost(notification),
                  icon: const Icon(Icons.phone),
                  label: const Text('Lihat Postingan'),
                  style: ElevatedButton.styleFrom(backgroundColor: _primaryGreen, foregroundColor: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}