import 'package:squeak/features/availability/data/model/appointments/mo/appointment_model.dart';
import 'package:squeak/features/layout/domain/entites/version/version_entity.dart';

class VersionModel extends VersionEntity {
  VersionModel({
    required super.success,
    required super.errors,
    required super.data,
    required super.message,
    required super.statusCode,
  });

  factory VersionModel.fromJson(Map<String, dynamic> json) => VersionModel(
        success: json["success"],
        errors: json["errors"],
        data: DataModel.fromJson(json["data"]),
        message: json["message"],
        statusCode: json["statusCode"],
      );
}

class DataModel extends DataEntity {
  DataModel({
    required super.version,
    required super.link,
    required super.forceToUpdate,
  });
  factory DataModel.fromJson(Map<String, dynamic> json) => DataModel(
    version: json["version"],
    link: json["link"],
    forceToUpdate: json["forceToUpdate"],
  );
}
