import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signalr_core/signalr_core.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/widgets/components/notifi_service.dart';
import 'package:squeak/core/widgets/single_tone_class.dart';
import 'package:squeak/features/layout/data/data_source/base_clinic_data_source.dart';
import 'package:squeak/features/layout/data/models/post_notification_model.dart';
import 'package:squeak/features/layout/data/repository/clinic_repo.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';
import 'package:squeak/features/layout/domain/use_case/post_use_case/post_notification_use_case.dart';
import 'package:squeak/features/layout/presentation/controller/notification_cubit/notification_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/home/home.dart';

import '../../../main.dart';
import '../../../main.dart';
import '../../network/end-points.dart';
import '../../service/service_locator.dart';
import 'package:awesome_notifications/awesome_notifications.dart' as awn;

class HupConnection {
  final serverUrl = '$baseApiUrlSqueak/notificationhub';
  HubConnection? hubConnection;
  initHubConnection() async {
    Future<String> tokenKey() async {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      return "${preferences.get('refreshToken')}";
    }

    print('hub Method Start');
    //configuration
    hubConnection = HubConnectionBuilder()
        .withUrl(
          serverUrl,
          HttpConnectionOptions(
            accessTokenFactory: tokenKey,
            client: IOClient(HttpClient()
              ..badCertificateCallback = (x, y, z) {
                return true;
              }),
            logMessageContent: true,
            withCredentials: true,
          ),
        )
        .withAutomaticReconnect()
        .build();
    //in case hub closed
    hubConnection!.onclose((exception) async {
      print(exception);
      await hubConnection!.start()!;
    });
    //start hub connection
    if (hubConnection!.state != HubConnectionState.connected) {
      await hubConnection!.start()!;
    }
    hubConnection!.on('ReceiveNotification', _handlRespnseOfHub);

    if (hubConnection!.state == HubConnectionState.connected) {
      print('//////////connected////////////////');
    }
  }

  void _handlRespnseOfHub(List? arguments) async {
    ///TODO (builder: (context) => RateAppointment()))
    // navigatorKey.currentState
    //     ?.push(MaterialPageRoute(builder: (context) => RateAppointment()));
    // push the hub response to ui
    print(arguments);
    // clean architecture configuration ============
    BaseClinicRemoteDataSource baseClinicRemoteDataSource =
        ClinicRemoteDataSource();
    BaseClinicRepo baseClinicRepo =
        ClinicRepository(baseClinicRemoteDataSource);
    List<NotificationPostEntity> posts =
        await PostNotificationUseCase(baseClinicRepo)
            .getPostNotificationUseCase();
    //================================================================================================

    //start of awesome notification package=
    for (int i = 0; i < posts.length; i++) {
      if (posts[i].id == arguments![1]) {
        DataContainer().updateData(posts[i]);

        buildNotification(arguments, posts[i]);
      }
    }

  }

  /// **************************** Local Awesome Notification ****************************

  // the configuration of awesome notification
  void awesomeNotificationsConfiguration() async {
    AwesomeNotifications().initialize(
      'resource://drawable/logo',
      [
        NotificationChannel(
          icon: 'resource://drawable/logo',
          channelShowBadge: true,
          importance: NotificationImportance.High,
          channelKey: 'posts_notifications0100',
          channelName: 'Posts Notifications',
          channelDescription: 'channelDescription',
          defaultRingtoneType: DefaultRingtoneType.Notification,
          enableLights: true,
          ledOffMs: 3000,
          playSound: true,
          criticalAlerts: true,
          onlyAlertOnce: true,
        ),
      ],
      debug: true,
    );

    await AwesomeNotifications()
        .isNotificationAllowed()
        .then((isAllowed) async {
          print('===========isAllowed ===============');
          print('===========isAllowed ===============');
          print('===========isAllowed ===============');
          print('isAllowed: $isAllowed');
          print('==============================');

          if (!isAllowed) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
  }

  //display notification
  void buildNotification(
      List<dynamic>? arguments, NotificationPostEntity post) async {
    print('buildNotification');
    print('$imageUrl${post.image}');

    // Create and display the notification
    awn.AwesomeNotifications().createNotification(
      content: awn.NotificationContent(
        displayOnForeground: true,
        displayOnBackground: true,

        notificationLayout: NotificationLayout.BigPicture,
        roundedLargeIcon: true,
        largeIcon: '$imageUrl${post.clinic.image}',
        icon: 'resource://drawable/logo',
        bigPicture: '$imageUrl${post.image}',
        id: -1, // Notification ID
        channelKey: 'posts_notifications0100', //
        title: post.content,
        body: post.title,
      ),
    );

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
      onNotificationCreatedMethod: onNotificationCreatedMethod,
      onNotificationDisplayedMethod: onNotificationDisplayedMethod,
    );
  }
}

Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  print('onActionReceivedMethod');
  navigatorKey.currentState
      ?.pushNamed('/postNotificationScreen', arguments: receivedAction);
}

Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification) async {
  print('onNotificationCreatedMethod');
}

Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification) async {
  print('onNotificationDisplayedMethod');
}

class MyAppNotifications {
  Future<void> initPlatformDartServer() async {
    Future<String> tokenKey() async {
      return "${CacheHelper.getData('refreshToken')}";
    }

    final connection = HubConnectionBuilder()
        .withUrl(
          '$baseApiUrlSqueak/notificationhub',
          HttpConnectionOptions(
            accessTokenFactory: tokenKey,
            client: IOClient(
              HttpClient()
                ..badCertificateCallback = (x, y, z) {
                  return true;
                },
            ),
            logMessageContent: true,
            withCredentials: true,
          ),
        )
        .withAutomaticReconnect()
        .build();

    connection.start()!.then((value) {
      connection.on(
        "ReceiveNotification",
        (arguments) {
          print('arguments5555555555555555555555555555555555555555555');
          print(arguments);
          scheduleMarchNotification(
            title: arguments![0],
            body: arguments![2],
          );
        },
      );
    });
    connection.onclose((exception) {
      initPlatformDartServer();
    });
    connection.onreconnecting((exception) {
      print('Error');
      print(exception);
    });
  }
}
