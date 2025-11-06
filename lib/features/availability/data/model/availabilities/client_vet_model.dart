class DataClient {
  DataClient({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });

  bool success;
  Map<String, List<dynamic>> errors;
  List<Datum>? data;
  String message;
  int statusCode;

  factory DataClient.fromJson(Map<String, dynamic> json) {
    return DataClient(
      success: json["success"],
      errors: Map<String, List<dynamic>>.from(json['errors']),
      data: json["data"] == null
          ? null
          : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
      message: json["message"],
      statusCode: json["statusCode"],
    );
  }
}

class Datum {
  Datum({
    required this.id,
    required this.name,
    required this.gender,
    required this.clientId,
  });

  String id;
  String name;
  int gender;
  String clientId;

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        name: json["name"],
        gender: json["gender"],
        clientId: json["clientId"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "gender": gender,
        "clientId": clientId,
      };
}
