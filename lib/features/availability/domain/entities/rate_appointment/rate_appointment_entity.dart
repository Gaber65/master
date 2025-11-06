class RateEntity {
  final bool success;
  final Map errors;
  final Map data;
  final String message;
  final int statusCode;

  RateEntity({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });
}
