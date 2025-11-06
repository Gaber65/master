import 'package:equatable/equatable.dart';

class ClinicDoctor extends Equatable {
  final String id;
  final String fullName;
  final String? imageName; // It's nullable as per your JSON data
  final String userName;

  const ClinicDoctor({
    required this.id,
    required this.fullName,
    required this.imageName,
    required this.userName,
  });

  factory ClinicDoctor.fromJson(Map<String, dynamic> json) {
    return ClinicDoctor(
      id: json['id'],
      fullName: json['fullName'],
      imageName: json['imageName'] ??
          'https://img.freepik.com/premium-vector/doctor-iconvector-illustration-isolated-white-backgroundeps-10_736051-1332.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.1.371333083.1702420710&semt=ais',
      userName: json['userName'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        imageName,
        userName,
      ];
}

class ClinicDoctorModel extends Equatable {
  final List<ClinicDoctor> data;

  const ClinicDoctorModel({
    required this.data,
  });

  factory ClinicDoctorModel.fromJson(Map<String, dynamic> json) {
    return ClinicDoctorModel(
      data: List<ClinicDoctor>.from(
          json['data'].map((userData) => ClinicDoctor.fromJson(userData))),
    );
  }

  @override
  List<Object> get props => [
        data,
      ];
}
