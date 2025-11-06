import 'package:equatable/equatable.dart';

class NotificationPostEntity extends Equatable {
  final String id;
  final String title;
  final String content;
  final String createdAt;
  final dynamic image;
  final String video;
  final String clinicId;
  final String specieId;
  final ClinicNotificationEntity clinic;
  final String specie;
  final int numberOfComments;

  NotificationPostEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.image,
    required this.video,
    required this.clinicId,
    required this.specieId,
    required this.clinic,
    required this.specie,
    required this.numberOfComments,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        createdAt,
        image,
        video,
        clinicId,
        specieId,
        clinic,
        specie,
        numberOfComments
      ];
}

class ClinicNotificationEntity extends Equatable {
  final String name;
  final String location;
  final String city;
  final String address;
  final String phone;
  final String code;
  final dynamic image;

  ClinicNotificationEntity({
    required this.name,
    required this.location,
    required this.city,
    required this.address,
    required this.phone,
    required this.code,
    required this.image,
  });

  @override
  List<Object?> get props =>
      [name, location, city, address, phone, code, image];
}
