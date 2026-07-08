class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'mahasiswa' or 'pengurus'
  final String? nim;
  final String? phone;
  final int? ormawaId; // If they are a pengurus of a specific ormawa

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nim,
    this.phone,
    this.ormawaId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'mahasiswa',
      nim: json['nim']?.toString(),
      phone: json['phone']?.toString(),
      ormawaId: json['ormawa_id'] != null 
          ? (json['ormawa_id'] is int ? json['ormawa_id'] : int.tryParse(json['ormawa_id'].toString()))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'nim': nim,
      'phone': phone,
      'ormawa_id': ormawaId,
    };
  }

  bool get isPengurus => role == 'pengurus' || role == 'ormawa_admin';
  bool get isMahasiswa => role == 'mahasiswa' || role == 'student';
  bool get isMpm => role == 'mpm';
  bool get isSuperAdmin => role == 'super_admin';
}
