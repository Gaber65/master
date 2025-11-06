import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_offline/flutter_offline.dart';
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';
import 'package:signalr_core/signalr_core.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';
import 'package:squeak/core/widgets/single_tone_class.dart';
import 'package:squeak/features/layout/data/data_source/base_clinic_data_source.dart';
import 'package:squeak/features/layout/data/repository/clinic_repo.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';
import 'package:squeak/features/layout/domain/use_case/post_use_case/post_notification_use_case.dart';
import 'package:squeak/test.dart';
import 'package:workmanager/workmanager.dart';
import '../network/dio.dart';
import 'observer.dart';
import '../service/service_locator.dart';
import '../widgets/components/notifi_service.dart';
import 'package:awesome_notifications/awesome_notifications.dart' as awn;

bool isArabic() {
  return Intl.getCurrentLocale() == 'ar';
}

// void callbackDispatcher() {
//   Workmanager().executeTask((taskName, inputData) async {
//     final serverUrl = '$baseApiUrlSqueak/notificationhub';
//     HubConnection? hubConnection;
//     Future<String> tokenKey() async {
//       return "${CacheHelper.getData('refreshToken')}";
//     }
//
//     print('hub Method Start');
//     //configuration
//     hubConnection = HubConnectionBuilder()
//         .withUrl(
//           serverUrl,
//           HttpConnectionOptions(
//             accessTokenFactory: tokenKey,
//             client: IOClient(HttpClient()
//               ..badCertificateCallback = (x, y, z) {
//                 return true;
//               }),
//             logMessageContent: true,
//             withCredentials: true,
//           ),
//         )
//         .withAutomaticReconnect()
//         .build();
//     //in case hub closed
//     hubConnection!.onclose((exception) async {
//       print(exception);
//       await hubConnection!.start()!;
//     });
//     //start hub connection
//     await hubConnection!.start()!;
//     hubConnection!.on('ReceiveNotification', _handlRespnseOfHub);
//
//     if (hubConnection!.state == HubConnectionState.connected) {
//       print('//////////connected////////////////');
//       return Future.value(true);
//     }
//
//     return Future.value(false);
//
//   });
// }
//
// void _handlRespnseOfHub(List? arguments) async {
//   // push the hub response to ui
//   print(arguments);
//   // clean architecture configuration ============
//   BaseClinicRemoteDataSource baseClinicRemoteDataSource =
//       ClinicRemoteDataSource();
//   BaseClinicRepo baseClinicRepo = ClinicRepository(baseClinicRemoteDataSource);
//   List<NotificationPostEntity> posts =
//       await PostNotificationUseCase(baseClinicRepo)
//           .getPostNotificationUseCase();
//   //================================================================================================
//
//   //start of awesome notification package=
//   for (int i = 0; i < posts.length; i++) {
//     if (posts[i].id == arguments![1]) {
//       DataContainer().updateData(posts[i]);
//
//       buildNotification(arguments, posts[i]);
//     }
//   }
// }
//
// void buildNotification(
//     List<dynamic>? arguments, NotificationPostEntity element) async {
//   print('buildNotification');
//
//   // Create and display the notification
//   awn.AwesomeNotifications().createNotification(
//     content: awn.NotificationContent(
//       roundedLargeIcon: true,
//       color: Colors.grey,
//       largeIcon: 'resource://drawable/picture',
//       backgroundColor: Colors.teal,
//       icon: 'resource://drawable/picture',
//       id: -1, // Notification ID
//       channelKey: 'posts_notifications0100', //
//       title: element.content,
//       body: element.title,
//     ),
//   );
//
//   await AwesomeNotifications().setListeners(
//     onActionReceivedMethod: onActionReceivedMethod,
//     onNotificationCreatedMethod: onNotificationCreatedMethod,
//     onNotificationDisplayedMethod: onNotificationDisplayedMethod,
//   );
// }

Future<void> mainBasic() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Workmanager().initialize(callbackDispatcher);

  await ServiceLocator().init();
  Bloc.observer = await MyBlocObserver();
  await CacheHelper.init();

  await DioFinalHelper.init();
  await initNotifications();
  // await initializeService();

  HttpOverrides.global = new PostHttpOverrides();
}

class PostHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

String formatDateTime(String dateTimeString) {
  DateTime dateTime = DateTime.parse(dateTimeString);
  return DateFormat('hh:mm a').format(dateTime);
}

String convertTimeFormat(String time24) {
  // Parse the 24-hour time string to a DateTime object
  DateTime time = DateFormat("HH:mm:ss").parse(time24);
  // Format the DateTime object to a 12-hour AM/PM string
  String time12 = DateFormat.jm().format(time);
  // Return the formatted string
  return time12;
}

String transform(String value) {
  // Split the string to extract date components
  List<String> parts = value.split(" ");
  String dayOfWeek = parts[0]; // e.g., Tue
  String month = parts[1]; // e.g., Feb
  int day = int.parse(parts[2]); // e.g., 20
  int year = int.parse(parts[3]); // e.g., 2024
  String time = parts[4]; // e.g., 19:05:58
  String timeZone = parts[6]; // e.g., (Eastern European Standard Time)

  // Parse the time components
  List<String> timeParts = time.split(":");
  int hours = int.parse(timeParts[0]);
  int minutes = int.parse(timeParts[1]);
  int seconds = int.parse(timeParts[2]);

  // Construct a DateTime object
  DateTime date =
      DateTime(year, _getMonth(month), day, hours, minutes, seconds);

  DateTime now = DateTime.now();
  int diffInSeconds =
      ((now.millisecondsSinceEpoch - date.millisecondsSinceEpoch) / 1000)
          .floor();

  if (diffInSeconds < 60) {
    return 'Just now';
  } else if (diffInSeconds < 3600) {
    int minutes = (diffInSeconds / 60).floor();
    return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
  } else if (diffInSeconds < 86400) {
    int hours = (diffInSeconds / 3600).floor();
    return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
  } else {
    int days = (diffInSeconds / 86400).floor();
    return '$days ${days == 1 ? 'day' : 'days'} ago';
  }
}

int _getMonth(String month) {
  switch (month) {
    case "Jan":
      return DateTime.january;
    case "Feb":
      return DateTime.february;
    case "Mar":
      return DateTime.march;
    case "Apr":
      return DateTime.april;
    case "May":
      return DateTime.may;
    case "Jun":
      return DateTime.june;
    case "Jul":
      return DateTime.july;
    case "Aug":
      return DateTime.august;
    case "Sep":
      return DateTime.september;
    case "Oct":
      return DateTime.october;
    case "Nov":
      return DateTime.november;
    case "Dec":
      return DateTime.december;
    default:
      throw Exception("Invalid month");
  }
}

class OfflineWidget extends StatelessWidget {
  final Widget onlineChild;
  final Widget offlineChild;

  const OfflineWidget({
    super.key,
    required this.onlineChild,
    required this.offlineChild,
  });

  @override
  Widget build(BuildContext context) {
    return OfflineBuilder(
      connectivityBuilder: (
        BuildContext context,
        ConnectivityResult connectivity,
        Widget child,
      ) {
        final bool isConnected = connectivity != ConnectivityResult.none;
        return isConnected ? onlineChild : offlineChild;
      },
      child: Center(child: CircularProgressIndicator()),
    );
  }

  static Future<void> showOfflineWidget(context) {
    return showDialog(
      context: context,
      builder: (context) {
        return const AlertDialog(
          title: Column(
            children: [
              Icon(
                Icons.wifi_off,
                color: Colors.red,
                size: 60,
              ),
              SizedBox(
                height: 14,
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('Check your connection'),
              ),
            ],
          ),
        );
      },
    );
  }
}
