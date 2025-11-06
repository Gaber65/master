import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/resources/constants_manager.dart';
import 'package:squeak/core/usecase/base_usecase.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';

import '../../../domain/entites/post/create_post_entites.dart';
import '../../../domain/entites/post/get_doctor_post_entitites.dart';
import '../../../domain/use_case/post_use_case/add_clinic_post_use_case.dart';
import '../../../domain/use_case/post_use_case/delete_clinic_post_use_case.dart';
import '../../../domain/use_case/post_use_case/get_clinic_post_use_case.dart';
import '../../../domain/use_case/post_use_case/get_doctor_posts_use_case.dart';
import '../../../domain/use_case/post_use_case/update_clinic_post_use_case.dart';

part 'post_state.dart';

class PostCubit extends Cubit<PostState> {
  PostCubit(
    this.getPostClinicUseCase,
    this.updatePostClinicUseCase,
    this.deletePostClinicUseCase,
    this.createPostClinicUseCase,
    this.getDoctorPostClinicUseCase,
  ) : super(PostInitial());

  List<Widget> reactions = [];
  List<bool> reactionFlag = [];
  void reactionMethod(int reactionKind) {
    print('reaction method');
    //happy emoji
    if (reactionKind == 1) {
      reactions = const [
        Text('😄 Gaber'),
        Text('😄 Ahmed'),
        Text('😄 Mahmoud'),
        Text('😄 Mohammed'),
        Text('😄 Aya'),
        Text('😄 Nehal'),
        Text('😄 Juba'),
      ];
      emit(PostInitial());
      return;
    } else if (reactionKind == 2) {
      reactions = const [
        Text('😔 Gaber'),
        Text('😔 Ahmed'),
        Text('😔 Mahmoud'),
        Text('😔 Mohammed'),
      ];
      emit(PostInitial());

      return;
    }
    reactions = [
      Text('😄 Gaber'),
      Text('😄 Ahmed'),
      Text('😄 Mahmoud'),
      Text('😄 Mohammed'),
      Text('😄 Aya'),
      Text('😄 Nehal'),
      Text('😄 Juba'),
      Text('😔 Gaber'),
      Text('😔 Ahmed'),
      Text('😔 Mahmoud'),
      Text('😔 Mohammed'),
    ];
    emit(PostInitial());
  }

  static PostCubit get(context) => BlocProvider.of(context);

  void noInternetConnection() {
    emit(NoEnternetConnection());
  }

  void removePostImage() async {
    postImage = null;
    postVideo = null;
    postCamera = null;
    emit(SqueakRemovePostImageState());
  }

  File? postImage;
  File? postVideo;
  File? postCamera;
  var picker = ImagePicker();

  Future<void> getPostImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      postImage = File(pickedFile.path);
      emit(PostImagePickedSuccessState(postImage!));
    } else {
      debugPrint('No image selected.');
      emit(PostImagePickedErrorState());
    }
  }

  Future<void> getPostVideo() async {
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      postVideo = File(pickedFile.path);
      emit(PostImagePickedSuccessState(postVideo!));
    } else {
      debugPrint('No image selected.');
      emit(PostImagePickedErrorState());
    }
  }

  Future<void> getPostCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      postCamera = File(pickedFile.path);
      emit(PostImagePickedSuccessState(postCamera!));
    } else {
      debugPrint('No image selected.');
      emit(PostImagePickedErrorState());
    }
  }

  CreatePostClinicUseCase createPostClinicUseCase;

  Future<void> createPost({
    required String title,
    required String content,
    required String image,
    required String video,
    required String clinicId,
    required String specieId,
    required String postId,
  }) async {
    emit(CreatePostLoadingState());
    final result = await createPostClinicUseCase(
      AddPostParameters(
        specieId: specieId,
        clinicId: clinicId,
        video: video,
        content: content,
        title: title,
        image: image,
        postId: postId,
      ),
    );
    result.fold(
      (l) => emit(CreatePostErrorState()),
      (r) => emit(CreatePostSuccessState(r)),
    );
  }

  UpdatePostClinicUseCase updatePostClinicUseCase;

  Future<void> updatePost({
    required String title,
    required String content,
    required String image,
    required String video,
    required String clinicId,
    required String specieId,
    required String postId,
  }) async {
    emit(UpdatePostLoadingState());
    final result = await updatePostClinicUseCase(
      AddPostParameters(
        specieId: specieId,
        clinicId: clinicId,
        video: video,
        content: content,
        title: title,
        image: image,
        postId: postId,
      ),
    );
    result.fold(
      (l) => emit(UpdatePostErrorState()),
      (r) => emit(UpdatePostSuccessState()),
    );
  }

  DeletePostClinicUseCase deletePostClinicUseCase;

  Future<void> deletePost({
    required String postId,
  }) async {
    emit(DeletePostLoadingState());
    final result = await deletePostClinicUseCase(
      AddPostParameters(
        specieId: '',
        clinicId: '',
        video: '',
        content: '',
        title: '',
        image: '',
        postId: postId,
      ),
    );
    result.fold(
      (l) => emit(DeletePostErrorState()),
      (r) => emit(DeletePostSuccessState(r)),
    );
  }

  // PostDoctorEntities? postEntities;
  // Future<void> getPost() async {
  //   emit(GetPostLoadingState());
  //   final result = await getPostClinicUseCase(NoParameters());
  //   result.fold(
  //       (l) => emit(GetPostErrorState()),
  //       (r) => {
  //             postEntities = r,
  //             emit(GetPostSuccessState(r)),
  //           });
  // }

  GetDoctorPostClinicUseCase getDoctorPostClinicUseCase;
  PostDoctorEntities? postDoctorEntities;

  // Future<void> getDoctorPost() async {
  //   emit(GetDoctorPostLoadingState());
  //   final result = await getDoctorPostClinicUseCase(
  //       GetPostParameters(pageNumber: allPostPageNumber));
  //   result.fold(
  //     (l) => emit(GetDoctorPostErrorState()),
  //     (r) => {
  //       postDoctorEntities = r,
  //       print(
  //           '*********************//////******** ${r} ***************//////*************'),
  //       emit(GetDoctorPostSuccessState(r)),
  //     },
  //   );
  // }

  List<Posts> doctorPosts = [];
  int allPostPageNumber = 1;
  List<Posts> doctorPostsModel = [];

  Future getAllDoctorPost({
    bool pagination = false,
  }) async {
    if (pagination) {
      emit(PaginationLoadingState());
    } else {
      emit(GetDoctorPostLoadingState());
    }
    final result = await getDoctorPostClinicUseCase(
      GetPostParameters(
        pageNumber: allPostPageNumber,
      ),
    );
    print(result);
    result.fold((l) {
      print(l.message);
      emit(GetDoctorPostErrorState());
    }, (r) {
      print(allPostPageNumber);
      print(doctorPosts.length);
      print(doctorPostsModel.length);
      doctorPostsModel = r.data!.getPost;
      if (doctorPostsModel.isNotEmpty) {
        allPostPageNumber++;
        doctorPosts.addAll(doctorPostsModel);

        emit(GetDoctorPostSuccessState(r));
      } else {
        emit(PaginationErrorState());
      }
    });
  }

  List<Posts> userPosts = [];
  int allPostUserPageNumber = 1;
  List<Posts> userPostsModel = [];
  PostDoctorData? condationPost;
  GetPostClinicUseCase getPostClinicUseCase;
  bool noInternet = false;
  String messageInter = '';
  Posts? post;

  Future getPostsForNotification({bool pagination = false,}) async {
    emit(GetPostLoadingState());
    final result = await getPostClinicUseCase(
      GetPostParameters(
        pageNumber: allPostUserPageNumber,
      ),
    );

    result.fold((l) {
      print(l.message);

      emit(GetPostErrorState());
    }, (r) {
      print(r.message);
      if (r.statusCode == 000) {
        noInternet = true;
        messageInter = r.message;
        emit(NoEnternetConnection());
      } else {
        noInternet = false;
        emit(NoEnternetConnection());
      }

      condationPost = r.data!;
      print('onononononononnoonn');
      print(condationPost!.getPost.where((element) {

        print(element.postId);
        print('=====');

        // if (element.postId == id) {
         print('matched');
          post = element;

        // }
        return true;
      }));
      emit(GetPostNotificationSuccessState());


      // userPostsModel = r.data!.getPost;
      // if (userPostsModel.isNotEmpty) {
      //   print(userPosts.length);
      //   userPosts.addAll(userPostsModel);
      //
      //   emit(GetPostSuccessState(r));
      // } else {
      //   emit(PaginationErrorState());
      // }
    });
  }

  Future getAllUserPost({
    bool pagination = false,
  }) async {
    if (pagination) {
      emit(PaginationLoadingState());
    } else {
      emit(GetPostLoadingState());
    }

    final result = await getPostClinicUseCase(
      GetPostParameters(
        pageNumber: allPostUserPageNumber,
      ),
    );

    result.fold((l) {
      print(l.message);

      emit(GetPostErrorState());
    }, (r) {
      print(r.message);
      if (r.statusCode == 000) {
        noInternet = true;
        messageInter = r.message;
        emit(NoEnternetConnection());
        print('111111111111111111111111111111111');
      } else {
        noInternet = false;
        emit(NoEnternetConnection());
      }
      print(
          'test cubit test cubit test cubit test cubit test cubit test cubit ');
      print(result);
      condationPost = r.data!;

      print('111111111111111111111111111111111');
      print('=============================================');
      print('userPostsModel.length = ${userPostsModel.length}');
      print(userPostsModel);
      print('=============================================');
      // print(r.data!.getPost.length);
      // print(userPostsModel);
      userPostsModel = r.data!.getPost;
      if (userPostsModel.isNotEmpty) {
        allPostUserPageNumber++;
        userPosts.clear();
        print(userPosts.length);
        userPosts.addAll(userPostsModel);

        emit(GetPostSuccessState(r));
      } else {
        emit(PaginationErrorState());
      }
      print('111111111111111111111111111111111');
    });
  }

  bool handleRefreshBool = false;

  Future<void> handleRefresh() async {
    handleRefreshBool = true;
    await Future.delayed(
      const Duration(seconds: 1),
      () {
        userPostsModel.clear();
        allPostUserPageNumber = 1;
        getAllUserPost().then((value) {
          if (userPostsModel.isEmpty) {
            userPosts.clear();
          }
        });
        handleRefreshBool = false;
      },
    );
    print(handleRefreshBool);
    emit(GetRefreshIndicatorState());
  }
}
