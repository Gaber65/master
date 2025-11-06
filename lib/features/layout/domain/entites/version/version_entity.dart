import 'package:equatable/equatable.dart';

class VersionEntity extends Equatable{
  final bool success;
  final Map errors;
  final DataEntity data;
  final String message;
  final int statusCode;

  VersionEntity({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [success,errors,data,message,statusCode];
}

class DataEntity extends Equatable{
  final String version;
  final String link;
  final bool forceToUpdate;

  DataEntity({
    required this.version,
    required this.link,
    required this.forceToUpdate,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [version,link,forceToUpdate];
}
