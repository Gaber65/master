import 'package:squeak/core/main_basic/cache_helper.dart';

import '../../../domain/entities/availabilities/get_availabilities_entities.dart';
import 'create_availabilities_model.dart';

class GetAvailabilitiesDateModel extends GetAvailabilitiesEntities {
  const GetAvailabilitiesDateModel({required super.availabilities});
  factory GetAvailabilitiesDateModel.fromJson(Map<String, dynamic> json) {
    return GetAvailabilitiesDateModel(
      availabilities: List.from(json['data']).map((e) => AvailabilitiesModel.fromJson(e)).toList()
          ,
    );
  }
}
