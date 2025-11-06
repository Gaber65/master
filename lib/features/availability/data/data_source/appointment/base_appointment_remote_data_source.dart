import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/availability/data/model/appointments/mo/appointment_model.dart';
import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';

abstract class BaseAppointmentRemoteDataSource {
  Future<AppointmentModel> baseRemoteGetAppointments();
}

class AppointmentDataSource implements BaseAppointmentRemoteDataSource {
  @override
  Future<AppointmentModel> baseRemoteGetAppointments() async {
    print('1234');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print(
        '`````````````````````````````````````````````phone```````````````````````````````````````````````````````');

    print(CacheHelper.getData('phone'));
    print(
        '$version$createAndGetAppointmentsEndPoint${CacheHelper.getData('phone')}');

    try {
      final response = await DioFinalHelper.getData(
          method:
              '$version$createAndGetAppointmentsEndPoint${CacheHelper.getData('phone')}');
      print('Live appointment:${response!.data}');
      print('====================================================');

      String jasonToString = json.encode(response.data);
      prefs.setString('usersAppointments', jasonToString);

      print("cache usersAppointments :${prefs.getString('usersAppointments')}");
      var model = AppointmentModel.fromjason(response.data).data.result;

      // cache done appointment and clinic logo for review screen
      List<List<String>> rate = [];
      for (int i = 0; i < model.length; i++) {
        if (model[i].statues == 3) {
          rate.add([model[i].id, model[i].clinicLogo]);
        }
      }
      print('========rate list ======');
      print(rate);
      CacheHelper.saveData(key: 'done reservations', value: json.encode(rate));
      print(CacheHelper.getData('done reservations'));

      //caching appointment date and time
      List<CachingAppointmentDateAndTime> appointmentDateAndTime = [];
      for (int i = 0; i < model.length; i++) {
        appointmentDateAndTime.add(
          CachingAppointmentDateAndTime(
            clinicCode: model[i].clinicCode,
            time: model[i].time,
            date: model[i].date,
          ),
        );
      }
      final jsonData = appointmentDateAndTime
          .map((appointment) => appointment.toJson())
          .toList();
      CacheHelper.saveData(
          key: '${CacheHelper.getData('phone')} appointment',
          value: json.encode(jsonData));
      print(
          '`````````````````````````````````````````````phone appointment```````````````````````````````````````````````````````');

      print(CacheHelper.getData(
        '${CacheHelper.getData('phone')} appointment',
      ));
      return AppointmentModel.fromjason(response.data);
    } on DioException catch (e) {
      print(
          '``````````````````````````````````````````````````i am in dio appointment exception``````````````````````````````````````````````````');

      print(e.response!.statusCode);
      print(e.response!.data);
      print(
          '``````````````````````````````````````````````````i am in dio appointment exception``````````````````````````````````````````````````');
      if (e.error.toString().contains('SocketException') &&
          prefs.getString('usersAppointments') != null) {
        String stringToJason = prefs.getString('usersAppointments')!;
        dynamic postsJason = json.decode(stringToJason);
        return AppointmentModel.fromjason(postsJason);
      } else {
        return AppointmentModel.fromjason(e.response!.data);
      }
    }
  }
}

class CachingAppointmentDateAndTime {
  final String clinicCode;
  final String time;
  final String date;

  Map<String, dynamic> toJson() {
    return {
      'clinicCode': clinicCode,
      'time': time,
      'date': date,
    };
  }

  CachingAppointmentDateAndTime({
    required this.clinicCode,
    required this.time,
    required this.date,
  });
  factory CachingAppointmentDateAndTime.fromJson(Map<String, dynamic> json) {
    return CachingAppointmentDateAndTime(
      clinicCode: json['clinicCode'],
      time: json['time'],
      date: json['date'],
    );
  }
}
