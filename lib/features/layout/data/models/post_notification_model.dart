import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';

class NotificationPostModel extends NotificationPostEntity {
  NotificationPostModel({
    required super.id,
    required super.title,
    required super.content,
    required super.createdAt,
    required super.image,
    required super.video,
    required super.clinicId,
    required super.specieId,
    required super.clinic,
    required super.specie,
    required super.numberOfComments,
  });
  factory NotificationPostModel.fromJson(Map<String, dynamic> json) =>
      NotificationPostModel(
        id: json["id"],
        title: json["title"],
        content: json["content"],
        createdAt: json["createdAt"],
        image: json["image"],
        video: json["video"],
        clinicId: json["clinicId"],
        specieId: json["specieId"]??'',
        clinic: ClinicNotificationModel.fromJson(json["clinic"]),
        specie: json["specie"]??'',
        numberOfComments: json["numberOfComments"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "content": content,
        "createdAt": createdAt,
        "image": image,
        "video": video,
        "clinicId": clinicId,
        "specieId": specieId,
        "clinic": ClinicNotificationModel(
                name: clinic.name,
                location: clinic.location,
                city: clinic.city,
                address: clinic.address,
                phone: clinic.phone,
                code: clinic.code,
                image: clinic.image)
            .toJson(),
        "specie": specie,
        "numberOfComments": numberOfComments,
      };
}

class ClinicNotificationModel extends ClinicNotificationEntity {
  ClinicNotificationModel(
      {required super.name,
      required super.location,
      required super.city,
      required super.address,
      required super.phone,
      required super.code,
      required super.image});

  factory ClinicNotificationModel.fromJson(Map<String, dynamic> json) =>
      ClinicNotificationModel(
        name: json["name"],
        location: json["location"],
        city: json["city"],
        address: json["address"],
        phone: json["phone"],
        code: json["code"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "location": location,
        "city": city,
        "address": address,
        "phone": phone,
        "code": code,
        "image": image,
      };
}
