class LookupResponse {
  final String id;
  final String name;
  final String code;
  final bool active;
  final String? createdAt;
  final String? updatedAt;

  LookupResponse({
    required this.id,
    required this.name,
    required this.code,
    required this.active,
    this.createdAt,
    this.updatedAt,
  });

  factory LookupResponse.fromJson(Map<String, dynamic> json) {
    return LookupResponse(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      active: json['active'] as bool? ?? true,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'active': active,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class PropertyTypeResponse {
  final String id;
  final String name;
  final String code;
  final bool active;
  final LookupResponse category;
  final String? createdAt;
  final String? updatedAt;

  PropertyTypeResponse({
    required this.id,
    required this.name,
    required this.code,
    required this.active,
    required this.category,
    this.createdAt,
    this.updatedAt,
  });

  factory PropertyTypeResponse.fromJson(Map<String, dynamic> json) {
    return PropertyTypeResponse(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      active: json['active'] as bool? ?? true,
      category: LookupResponse.fromJson(json['category'] as Map<String, dynamic>? ?? {}),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'active': active,
      'category': category.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class PropertySizeResponse {
  final String id;
  final String name;
  final String code;
  final bool active;
  final PropertyTypeResponse type;
  final String unitType;
  final String? createdAt;
  final String? updatedAt;

  PropertySizeResponse({
    required this.id,
    required this.name,
    required this.code,
    required this.active,
    required this.type,
    required this.unitType,
    this.createdAt,
    this.updatedAt,
  });

  factory PropertySizeResponse.fromJson(Map<String, dynamic> json) {
    return PropertySizeResponse(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      active: json['active'] as bool? ?? true,
      type: PropertyTypeResponse.fromJson(json['type'] as Map<String, dynamic>? ?? {}),
      unitType: json['unitType'] as String? ?? 'SQFT',
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'active': active,
      'type': type.toJson(),
      'unitType': unitType,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
