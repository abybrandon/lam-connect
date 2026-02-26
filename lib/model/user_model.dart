class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String employeeId;
  final String division;
  final String position;
  final String photoUrl;
  final int leaveQuota;
  final String token;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.employeeId,
    required this.division,
    required this.position,
    required this.photoUrl,
    required this.leaveQuota,
    required this.token,
  });

  // Mapping dari JSON ke Model
  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    final user = json['user'];
    return UserModel(
      uid: user['uid'] ?? "",
      nama: user['nama'] ?? "",
      email: user['email'] ?? "",
      employeeId: user['employee_id'] ?? "",
      division: user['division'] ?? "",
      position: user['position'] ?? "",
      photoUrl: user['photo_url'] ?? "https://via.placeholder.com/150",
      leaveQuota: user['leave_quota'] ?? 0,
      token: token,
    );
  }
}