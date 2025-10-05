import 'package:equatable/equatable.dart';

// API Request Models
class AuthRequest extends Equatable {
  final String usernameOrEmail;
  final String password;

  const AuthRequest({
    required this.usernameOrEmail,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'usernameOrEmail': usernameOrEmail,
      'password': password,
    };
  }

  @override
  List<Object?> get props => [usernameOrEmail, password];
}

class SelfRegistrationRequest extends Equatable {
  final String name;
  final String displayName;
  final String email;
  final String phoneNumber;
  final DateTime dateOfBirth;
  final String gender;
  final String idType;
  final String idNumber;
  final String address;
  final String? bio;

  const SelfRegistrationRequest({
    required this.name,
    required this.displayName,
    required this.email,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.idType,
    required this.idNumber,
    required this.address,
    this.bio,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'displayName': displayName,
      'email': email,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'idType': idType,
      'idNumber': idNumber,
      'address': address,
      'bio': bio,
    };
  }

  @override
  List<Object?> get props => [
        name,
        displayName,
        email,
        phoneNumber,
        dateOfBirth,
        gender,
        idType,
        idNumber,
        address,
        bio,
      ];
}

class RefreshTokenRequest extends Equatable {
  final String refreshToken;

  const RefreshTokenRequest({required this.refreshToken});

  Map<String, dynamic> toJson() {
    return {
      'refreshToken': refreshToken,
    };
  }

  @override
  List<Object?> get props => [refreshToken];
}

// API Response Models
class AuthResponse extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final UserInfo user;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      tokenType: json['tokenType'] ?? 'Bearer',
      expiresIn: json['expiresIn'] ?? 0,
      user: UserInfo.fromJson(json['user'] ?? {}),
    );
  }

  @override
  List<Object?> get props =>
      [accessToken, refreshToken, tokenType, expiresIn, user];
}

class UserInfo extends Equatable {
  final String uid;
  final String username;
  final String email;
  final String userType;
  final bool isActive;
  final String? status;
  final String? passwordStrength;
  final bool? requirePasswordChange;
  final String? lastLoginAt;
  final String? createdAt;
  final List<String>? designations;

  const UserInfo({
    required this.uid,
    required this.username,
    required this.email,
    required this.userType,
    required this.isActive,
    this.status,
    this.passwordStrength,
    this.requirePasswordChange,
    this.lastLoginAt,
    this.createdAt,
    this.designations,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      uid: json['uid'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      userType: json['userType'] ?? '',
      isActive: json['status'] == 'ACTIVE' || json['isActive'] == true,
      status: json['status'],
      passwordStrength: json['passwordStrength'],
      requirePasswordChange: json['requirePasswordChange'],
      lastLoginAt: json['lastLoginAt'],
      createdAt: json['createdAt'],
      designations: json['designations'] != null
          ? List<String>.from(json['designations'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'userType': userType,
      'isActive': isActive,
      'status': status,
      'passwordStrength': passwordStrength,
      'requirePasswordChange': requirePasswordChange,
      'lastLoginAt': lastLoginAt,
      'createdAt': createdAt,
      'designations': designations,
    };
  }

  @override
  List<Object?> get props => [
        uid,
        username,
        email,
        userType,
        isActive,
        status,
        passwordStrength,
        requirePasswordChange,
        lastLoginAt,
        createdAt,
        designations
      ];
}

class SelfRegistrationResponse extends Equatable {
  final String message;
  final String profileUid;
  final String username;
  final String email;
  final DateTime registrationDate;
  final bool requirePasswordChange;
  final String loginInstructions;

  const SelfRegistrationResponse({
    required this.message,
    required this.profileUid,
    required this.username,
    required this.email,
    required this.registrationDate,
    required this.requirePasswordChange,
    required this.loginInstructions,
  });

  factory SelfRegistrationResponse.fromJson(Map<String, dynamic> json) {
    return SelfRegistrationResponse(
      message: json['message'] ?? '',
      profileUid: json['profileUid'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      registrationDate: DateTime.parse(
          json['registrationDate'] ?? DateTime.now().toIso8601String()),
      requirePasswordChange: json['requirePasswordChange'] ?? true,
      loginInstructions: json['loginInstructions'] ?? '',
    );
  }

  @override
  List<Object?> get props => [
        message,
        profileUid,
        username,
        email,
        registrationDate,
        requirePasswordChange,
        loginInstructions,
      ];
}

// API Response Wrapper
class ApiResponse<T> extends Equatable {
  final bool success;
  final int status;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.status,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
      Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJsonT) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [success, status, message, data];
}
