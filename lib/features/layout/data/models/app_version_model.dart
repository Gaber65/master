import 'package:squeak/features/layout/domain/entites/app_version/app_version.dart';

class AppVersionModel extends AppVersion {
  AppVersionModel(
    super.status,
    super.errors,
    super.data,
    super.message,
    super.statusCode,
  );
  factory AppVersionModel.fromJson(Map<String, dynamic> json) =>
      AppVersionModel(
        json['success'],
        json['errors'],
        DataModel.fromjson(json['data']),
        json['message'],
        json['statusCode'],
      );
}

class DataModel extends Data {
  DataModel(
    super.version,
    super.link,
    super.forceToUpdate,
  );

  factory DataModel.fromjson(Map<String, dynamic> json) => DataModel(
        json['version'],
        json['link'],
        json['forceToUpdate'],
      );
}
