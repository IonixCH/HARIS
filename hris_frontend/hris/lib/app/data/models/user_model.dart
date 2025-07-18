class User {
  final int id;
  final String name;
  final String email;
  final String? username;
  final String? sessionId;
  final String? phone; 
  final String? position;
  final int? departmentId;
  final String? departmentName;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.username,
    this.sessionId,
    this.phone, 
    this.position,
    this.departmentId,
    this.departmentName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] ?? json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? json['login'] ?? '',
      username: json['username'] ?? json['login'],
      sessionId: json['session_token'] ?? json['session_id'],
      phone: json['phone'] ?? '',
      position: json['job_name'] ?? json['position'] ?? '',
      departmentId: json['department_id'],
      departmentName: json['department_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'session_id': sessionId,
      'phone': phone,
      'position': position,
      'department_id': departmentId,
      'department_name': departmentName,
    };
  }
}

class LoginRequest {
  final String username;  
  final String password;

  LoginRequest({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

class RegisterRequest {
  final String username;
  final String name;
  final String email;
  final String password;
  final String? confirmPassword;
  final String? phone;

  RegisterRequest({
    required this.username,
    required this.name,
    required this.email,
    required this.password,
    this.confirmPassword,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    final data = {
      'username': username,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone

    };
    
    if (confirmPassword != null) {
      data['confirm_password'] = confirmPassword!;
    }
    
    return data;
  }
}

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
    );
  }
}
