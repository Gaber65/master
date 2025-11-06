import 'package:equatable/equatable.dart';

class StatusErrorMessageModel extends Equatable {
  final Map<String, List<dynamic>>? error;
  final String message;
  final int code;
  final dynamic? isNetwork;

  const StatusErrorMessageModel({
    required this.error,
    required this.message,
    required this.code,
    this.isNetwork,
  });

  factory StatusErrorMessageModel.fromJson(Map<String, dynamic> json) {
    return StatusErrorMessageModel(
      error: Map<String, List<dynamic>>.from(json['errors']),
      message: json['message'],
      code: json['statusCode'],
      isNetwork: json['isNetwork'],
    );
  }
  @override
  List<Object?> get props => [
        error,
        message,
        code,
      ];
}
