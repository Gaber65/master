import 'package:equatable/equatable.dart';

import 'create_availabilities_entities.dart';

class GetAvailabilitiesEntities extends Equatable {
  final List<Availabilities> availabilities;

  const GetAvailabilitiesEntities({
    required this.availabilities,
  });

  @override
  List<Object> get props => [
        availabilities,
      ];
}
