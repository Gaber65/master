import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import '../../widgets/components/hub_connection.dart';
import '../end-points.dart';
import 'helper_model/helper_model.dart';
import 'package:http_parser/http_parser.dart';
part 'helper_state.dart';

class UploadPlace {
  int postImages = 1;
  int petsImages = 2;
  int uploads = 3;
  int usersImages = 4;
  int postVideos = 5;
  int commentImages = 6;
  int clinicImage = 7;
  int messageImage = 8;
  int messageRecord = 9;
}

class HelperCubit extends Cubit<HelperState> {
  HelperCubit() : super(HelperInitial());

  static HelperCubit get(context) => BlocProvider.of(context);

  HelperModel? modelImage;

  Future<void> getGlobalImage({
    required File file,
    required int uploadPlace,
  }) async {
    String fileName = file.path.split('/').last;
    String filePath = file.path;
    emit(ImageHelperLoading());
    final dio = await Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveDataWhenStatusError: true,
        baseUrl: '$baseApiUrlSqueak$version',
        headers: {
          'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
          // 'Content-Type': 'multipart/form-data'
        },
      ),
    ).post(
      imageHelperEndPoint,
      data: FormData.fromMap({
        "File": await MultipartFile.fromFile(
          filePath,
          filename: fileName,
          contentType:  MediaType("image", "jpeg"), //add this
        ),
        'UploadPlace': '$uploadPlace'
      }),
      onReceiveProgress: (count, total) {
        print('$count , $total');
      },
    ).then((value) {
      modelImage = HelperModel.fromJson(value.data);
      emit(ImageHelperSuccess(HelperModel.fromJson(value.data)));
      print(modelImage!.data);
    }).catchError((onError) {
      print("******************$onError********************");
      emit(ImageHelperError());
    });
  }

  HelperModel? modelVideo;

  Future<void> getGlobalVideo({
    required File file,
    required int uploadPlace,
  }) async {
    String fileName = file.path.split('/').last;
    String filePath = file.path;
    emit(ImageHelperLoading());
    final dio = await Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveDataWhenStatusError: true,
        baseUrl: '$baseApiUrlSqueak$version',
        headers: {
          'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
          // 'Content-Type': 'multipart/form-data'
        },
      ),
    ).post(
      videoHelperEndPoint,
      data: FormData.fromMap({
        "File": await MultipartFile.fromFile(
          filePath,
          filename: fileName,
          contentType: new MediaType("video", "mp4"), //add this
        ),
        'UploadPlace': '$uploadPlace'
      }),
      onReceiveProgress: (count, total) {
        print('$count , $total');
      },
    ).then((value) {
      modelVideo = HelperModel.fromJson(value.data);
      emit(ImageHelperSuccess(HelperModel.fromJson(value.data)));
      print(modelVideo!.data);
    }).catchError((onError) {
      print("******************$onError********************");
      emit(ImageHelperError());
    });
  }

  HelperModel? modelSound;

  Future<void> getGlobalSound({
    required File file,
    required int uploadPlace,
  }) async {
    String fileName = file.path.split('/').last;
    String filePath = file.path;
    emit(ImageHelperLoading());
    try {
      final dio = await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveDataWhenStatusError: true,
          baseUrl: '$baseApiUrlSqueak$version',
          headers: {
            'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
            // 'Content-Type': 'multipart/form-data'
          },
        ),
      ).post(
        audioHelperEndPoint,
        data: FormData.fromMap({
          "File": await MultipartFile.fromFile(
            filePath,
            filename: fileName,
            contentType: new MediaType(
              "audio",
              "Acc",
            ), //add this
          ),
          'UploadPlace': '$uploadPlace'
        }),
        onReceiveProgress: (count, total) {
          print('$count , $total');
        },
      );
      modelSound = HelperModel.fromJson(dio.data);
      emit(ImageHelperSuccess(HelperModel.fromJson(dio.data)));
      print(modelSound!.data);
    } on DioException catch (error) {
      emit(ImageHelperError());
      print(error.response);
    }
  }

  Future permissionHandler() async {
    await Permission.notification.request();

    await MyAppNotifications().initPlatformDartServer();
  }
}
