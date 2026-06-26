import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pbm_projek/screens/sharing/post_detail_screen.dart';
import 'package:pbm_projek/utils/user_helper.dart';
import '../../widgets/bottom_nav.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/post_model.dart';
import 'exchange_request_modal.dart';
import 'package:url_launcher/url_launcher.dart';

class SharingScreen extends StatefulWidget {
  const SharingScreen({super.key});

  @override
  State<SharingScreen> createState() => _SharingScreenState();
}

class _SharingScreenState extends State<SharingScreen> {
  String _activeFilter = 'Semua';
  final FirestoreService _firestoreService = FirestoreService();
  List<PostModel> _posts = [];
  bool _isLoading = true;

  static const Color _primaryGreen = Color(0xFF2D6A2D);
  static const Color _lightGreen = Color(0xFF4CAF50);
  static const Color _bgGreen = Color(0xFFEEF7EE);

  void _confirmDeletePost(String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Postingan'),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin menghapus postingan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestoreService.deletePost(postId);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Postingan berhasil dihapus'),
                      backgroundColor: _primaryGreen,
                    ),
                  );
                  _loadPosts();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<String> _getUsername(String userId) async {
    try {
      final userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userData.exists) {
        final data = userData.data()!;
        return data['username'] ?? (userId.length >= 8 ? userId.substring(0, 8) : userId);
      }
      return userId.length >= 8 ? userId.substring(0, 8) : userId;
    } catch (e) {
      return userId.length >= 8 ? userId.substring(0, 8) : userId;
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

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      String? filterTipe;
      if (_activeFilter == 'Saya Punya') {
        filterTipe = 'Saya punya';  // lowercase 'p'
      } else if (_activeFilter == 'Saya Butuh') {
        filterTipe = 'Saya butuh';  // lowercase 'b'
      }
      final posts = await _firestoreService.getPosts(filterTipe: filterTipe);
      if (mounted) {
        setState(() {
          _posts = posts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal load posts: $e')),
        );
      }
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

  @override
  Widget build(BuildContext context) {
    final currentUserId = UserHelper.userId ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Berbagi & Tukar',
          style: TextStyle(
            color: _primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: _primaryGreen.withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.pushNamed(context, '/sharing-post');
          },
          backgroundColor: _primaryGreen,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add, size: 28),
          label: const Text(
            'Buat Postingan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: Column(
        children: [
          _buildFilterTabs(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _posts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text('Belum ada postingan', style: TextStyle(color: Colors.grey[600])),
                            const SizedBox(height: 8),
                            Text('Jadilah yang pertama membuat post!', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _posts.length,
                        itemBuilder: (context, index) {
                          return _buildPostCard(_posts[index], currentUserId);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Semua', 'Saya Punya', 'Saya Butuh'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      color: Colors.white,
      child: Row(
        children: filters.map((filter) {
          final isActive = _activeFilter == filter;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _activeFilter = filter;
                });
                _loadPosts();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? _primaryGreen : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isActive ? _primaryGreen : const Color(0xFFB5D5B5),
                  ),
                ),
                child: Text(
                  filter,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isActive ? Colors.white : _primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPostCard(PostModel post, String currentUserId) {
    final isOwnPost = post.userId == currentUserId;
    return FutureBuilder<String>(
      future: _getUsername(post.userId),
      builder: (context, snapshot) {
        final displayName = snapshot.data ?? (post.userId.length >= 8 ? post.userId.substring(0, 8) : post.userId);
        final firstLetter = displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PostDetailScreen(
                  post: post,
                  currentUserId: currentUserId,
                ),
              ),
            ).then((_) => _loadPosts());
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _bgGreen,
                      child: Text(
                        firstLetter,
                        style: const TextStyle(
                          color: _primaryGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName, 
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.grey, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                _formatTime(post.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(post.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getStatusText(post.status),
                        style: TextStyle(
                          color: _getStatusTextColor(post.status),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _bgGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getItemIcon(post.namaBarang),
                        size: 40,
                        color: _primaryGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${post.tipe}: ${post.namaBarang}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            post.jumlahBarang,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: _primaryGreen, size: 16),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  post.lokasi,
                                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (isOwnPost) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostDetailScreen(
                                post: post,
                                currentUserId: currentUserId,
                              ),
                            ),
                          ).then((_) => _loadPosts());
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Edit'),
                        style: TextButton.styleFrom(foregroundColor: Colors.blue),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _confirmDeletePost(post.id!),
                        icon: const Icon(Icons.delete, size: 18),
                        label: const Text('Hapus'),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildActionButton(post, isOwnPost, currentUserId),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(PostModel post, bool isOwnPost, String currentUserId) {
    if (isOwnPost) return const SizedBox.shrink();
    
    if (post.status == 'menunggu') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.hourglass_empty, size: 24),
          label: const Text('MENUNGGU PERSETUJUAN', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE0E0E0),
            foregroundColor: const Color(0xFF888888),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
        ),
      );
    } else if (post.status == 'selesai') {
      return FutureBuilder<String>(
        future: _getPhoneNumber(post.userId),
        builder: (context, snapshot) {
          final phoneNumber = snapshot.data ?? '';
          return SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                if (phoneNumber.isNotEmpty) {
                  _openWhatsApp(phoneNumber);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nomor WhatsApp tidak tersedia')),
                  );
                }
              },
              icon: const Icon(Icons.phone, size: 24),
              label: const Text('HUBUNGI VIA WHATSAPP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryGreen,
                side: const BorderSide(color: _primaryGreen, width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          );
        },
      );
    } else {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => ExchangeRequestModal(
                post: post,
                currentUserId: currentUserId,
              ),
            );
          },
          icon: const Icon(Icons.handshake, size: 24),
          label: const Text('Minta Tukar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'tersedia': return const Color(0xFFD4EDD4);
      case 'menunggu': return const Color(0xFFFFF3CD);
      case 'selesai': return const Color(0xFFD4EDD4);
      default: return Colors.grey[200]!;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'tersedia': return _primaryGreen;
      case 'menunggu': return const Color(0xFF856404);
      case 'selesai': return _primaryGreen;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'tersedia': return 'Tersedia';
      case 'menunggu': return 'Menunggu';
      case 'selesai': return 'Disetujui';
      default: return status;
    }
  }

  String _formatTime(DateTime? time) {
    if (time == null) return 'Baru saja';
    try {
      final now = DateTime.now();
      final diff = now.difference(time);
      if (diff.inMinutes < 1) return 'Baru saja';
      if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
      if (diff.inHours < 24) return '${diff.inHours} jam lalu';
      if (diff.inDays < 30) return '${diff.inDays} hari lalu';
      return '${time.day}/${time.month}/${time.year}';
    } catch (e) {
      return 'Baru saja';
    }
  }

  IconData _getItemIcon(String item) {
    if (item.toLowerCase().contains('tomat')) return Icons.local_florist;
    if (item.toLowerCase().contains('cabai')) return Icons.eco;
    if (item.toLowerCase().contains('pupuk')) return Icons.grass;
    return Icons.inventory_2;
  }
}