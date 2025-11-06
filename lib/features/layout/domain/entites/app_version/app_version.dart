import 'package:equatable/equatable.dart';

class AppVersion extends Equatable {
  final bool status;
  final Map errors;
  final Data data;
  final String message;
  final int statusCode;

  AppVersion(
      this.status, this.errors, this.data, this.message, this.statusCode);

  @override
  // TODO: implement props
  List<Object?> get props =>[status,errors,data,message,statusCode];
}

class Data extends Equatable {
  final String version;
  final String link;
  final bool forceToUpdate;

  Data(this.version, this.link, this.forceToUpdate);

  @override
  // TODO: implement props
  List<Object?> get props => [version, link, forceToUpdate];
}
