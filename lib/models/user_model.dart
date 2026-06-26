class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String role;
  final String verificationStatus;
  final String accountStatus;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.role,
    required this.verificationStatus,
    required this.accountStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      role: json['role'] ?? 'User',
      verificationStatus: json['verificationStatus'] ?? 'Pending',
      accountStatus: json['accountStatus'] ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'mobileNumber': mobileNumber,
      'role': role,
      'verificationStatus': verificationStatus,
      'accountStatus': accountStatus,
    };
  }
}
