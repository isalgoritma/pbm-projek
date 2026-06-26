class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String username;
  final String phone;
  final String photoUrl;
  final String bio;
  final String joinDate;
  final bool isAdmin;
  final bool dailyReminderEnabled;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.username,
    required this.phone,
    required this.photoUrl,
    required this.bio,
    required this.joinDate,
    this.isAdmin = false,
    this.dailyReminderEnabled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'username': username,
      'phone': phone,
      'photoUrl': photoUrl,
      'bio': bio,
      'joinDate': joinDate,
      'isAdmin': isAdmin,
      'dailyReminderEnabled': dailyReminderEnabled,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      username: map['username'] ?? '',
      phone: map['phone'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      bio: map['bio'] ?? 'Pengguna CircuFarm',
      joinDate: map['joinDate'] ?? DateTime.now().toIso8601String(),
      isAdmin: map['isAdmin'] ?? false,
      dailyReminderEnabled: map['dailyReminderEnabled'] ?? false,
    );
  }
}