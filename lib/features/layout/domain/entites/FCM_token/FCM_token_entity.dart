class FcmTokenEntity {
  final bool success;
  final ErrorsEntity errors;
  final String data;
  final String message;
  final int statusCode;

  FcmTokenEntity({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });




}

class ErrorsEntity {
  ErrorsEntity();

}
