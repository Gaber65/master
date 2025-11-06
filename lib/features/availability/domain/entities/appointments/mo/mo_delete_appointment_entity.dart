import 'package:equatable/equatable.dart';

class MoDeleteAppointmentsEntity extends Equatable {
  final bool success;
  final Map errors;
  final Map data;
  final String message;
  final int statusCode;


  MoDeleteAppointmentsEntity({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });

  @override
  List<Object> get props => [success,errors,data,message,statusCode];

}
