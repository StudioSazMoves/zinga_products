import 'package:equatable/equatable.dart';

import 'warehouse_location_model.dart';
import 'warehouse_status_model.dart';
import 'warehouse_type_model.dart';

/// The core immutable Enterprise Warehouse Entity for ZINGA PRODUCTS ERP.
/// Designed to support massive scale, multi-branch, and multi-country operations.
class WarehouseModel extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? description;

  final WarehouseType type;
  final WarehouseStatus status;

  final WarehouseLocationModel location;

  final String? managerId;
  final String? managerName;
  final String? phone;
  final String? email;

  final double storageCapacity;
  final bool isTemperatureControlled;
  final bool isHumidityControlled;

  final DateTime createdDate;
  final DateTime updatedDate;
  final String createdBy;
  final String updatedBy;

  // මෙතන තිබුණු 'const' වචනය අයින් කළා!
  // මෙතනට 'const' වචනය දාන්න 👇
  const WarehouseModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.type,
    required this.status,
    required this.location,
    this.managerId,
    this.managerName,
    this.phone,
    this.email,
    this.storageCapacity = 0.0,
    this.isTemperatureControlled = false,
    this.isHumidityControlled = false,
    required this.createdDate,
    required this.updatedDate,
    required this.createdBy,
    required this.updatedBy,
  });

  WarehouseModel copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    WarehouseType? type,
    WarehouseStatus? status,
    WarehouseLocationModel? location,
    String? managerId,
    String? managerName,
    String? phone,
    String? email,
    double? storageCapacity,
    bool? isTemperatureControlled,
    bool? isHumidityControlled,
    DateTime? createdDate,
    DateTime? updatedDate,
    String? createdBy,
    String? updatedBy,
  }) {
    return WarehouseModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      location: location ?? this.location,
      managerId: managerId ?? this.managerId,
      managerName: managerName ?? this.managerName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      storageCapacity: storageCapacity ?? this.storageCapacity,
      isTemperatureControlled: isTemperatureControlled ?? this.isTemperatureControlled,
      isHumidityControlled: isHumidityControlled ?? this.isHumidityControlled,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      type: WarehouseTypeExtension.fromJsonString(json['type'] as String? ?? ''),
      status: WarehouseStatusExtension.fromJsonString(json['status'] as String? ?? ''),
      location: WarehouseLocationModel.fromJson(json['location'] as Map<String, dynamic>? ?? {}),
      managerId: json['managerId'] as String?,
      managerName: json['managerName'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      storageCapacity: (json['storageCapacity'] as num?)?.toDouble() ?? 0.0,
      isTemperatureControlled: json['isTemperatureControlled'] as bool? ?? false,
      isHumidityControlled: json['isHumidityControlled'] as bool? ?? false,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : DateTime.now(),
      createdBy: json['createdBy'] as String? ?? 'SYSTEM',
      updatedBy: json['updatedBy'] as String? ?? 'SYSTEM',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'description': description,
      'type': type.toJsonString,
      'status': status.toJsonString,
      'location': location.toJson(),
      'managerId': managerId,
      'managerName': managerName,
      'phone': phone,
      'email': email,
      'storageCapacity': storageCapacity,
      'isTemperatureControlled': isTemperatureControlled,
      'isHumidityControlled': isHumidityControlled,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    description,
    type,
    status,
    location,
    managerId,
    managerName,
    phone,
    email,
    storageCapacity,
    isTemperatureControlled,
    isHumidityControlled,
    createdDate,
    updatedDate,
    createdBy,
    updatedBy,
  ];
}