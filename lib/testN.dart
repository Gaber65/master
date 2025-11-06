import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:squeak/main.dart';

Future<void> postNotification(String title,String content) async {
  var dio = Dio();
  
   
   var headers = {
     'Accept': '*/*',
     'User-Agent': 'Thunder Client (https://www.thunderclient.com)',
     'Content-Type': 'applgetication/json',
     'Authorization': 'key=AAAApN7ozIk:APA91bH9LkCCvQxp57so-6g0QAIGxO2Sd6bTpc2JV1MoysX0NZp0BjggELSJVYOzEVTWsbiQYLQxMC9ON-0tcDsCKeMIOjLAqAx61tRuOMxMvGSE7lFI9qdRM6ZemLVP1sPY8hNzDK9l'
   };
   
   var url = 'https://fcm.googleapis.com/fcm/send';
  
   var body = {
     "to": "fXXHIkC7RFi9I9VTFsMb8e:APA91bEXGjSaXsJ2yeHGS5m90QOiyqqx38AH5o6KnMC0-M5bEbTI1pU51pVEbYbnfsWhxizYaLsNWGUp_cvWCLZgjwUDvElhCiCY9a5DQ8_QbfiUwnZ2lYp9EED_A_A_dm3LNBaeEoIm",
     "notification": {
       "title": title,
       "body": content
     }
   };
  
   try {
     var response = await dio.post(url,
       options: Options(headers: headers),
       data: body,
     );
  
     if (response.statusCode! == 200 ) {
       print(response.data);
     } else {
       print(response.statusMessage);
     }
   } catch (e) {
     print('Error: $e');
   } finally {
     dio.close();
   }
}

class TestN extends StatelessWidget {
  const TestN({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(onPressed: () async{
          await postNotification('hi','how are you ');
        }, child: Text('press')),
      ),
    );
  }
}