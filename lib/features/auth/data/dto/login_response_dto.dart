class LoginResponseDto {
  final String token;
  final String username;
  final List<String> roles;
  final String accessToken;
  final String tokenType;

  LoginResponseDto({
    required this.token,
    required this.username,
    required this.roles,
    required this.accessToken,
    required this.tokenType,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      token: json['token'] as String? ?? '',
      username: json['username'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      accessToken: json['access_token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'username': username,
      'roles': roles,
      'access_token': accessToken,
      'token_type': tokenType,
    };
  }
}