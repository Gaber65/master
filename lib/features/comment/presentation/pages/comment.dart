import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconly/iconly.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/helper/helper_cubit.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/features/comment/presentation/components/loading_comment.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_state.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';

import '../../../../core/network/end-points.dart';
import '../../../../core/service/service_locator.dart';
import '../../../../generated/l10n.dart';
import '../../../setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../components/success_comment.dart';
import '../controller/comment_cubit.dart';

class CommentScreen extends StatefulWidget {
  const CommentScreen(
      {Key? key, required this.postId, required this.clinicCode})
      : super(key: key);
  final String postId;
  final String clinicCode;

  @override
  State<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends State<CommentScreen> {
  var commentController = TextEditingController();

  var scaffoldKey = GlobalKey<ScaffoldState>();

  //passing multiple quickly presses
  bool _commentUpLPloadInProgress = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<SqueakCubit>()..getOwnerPits(),
        ),
        BlocProvider(
          create: (context) => sl<CommentCubit>()
            ..getComment(
              postId: widget.postId,
              clinicCode: widget.clinicCode,
            ),
        ),
        BlocProvider(
          create: (context) => sl<HelperCubit>(),
        ),
      ],
      child: BlocConsumer<CommentCubit, CommentState>(
        listener: (context, state) {
          if (state is CommentImagePickedSuccessState) {
            HelperCubit.get(context).getGlobalImage(
                file: state.file, uploadPlace: UploadPlace().commentImages);
          }
          if (state is DeleteCommentSuccess) {
            CommentCubit.get(context).commentEntities = null;
            CommentCubit.get(context).getComment(
              postId: widget.postId,
              clinicCode: widget.clinicCode,
            );
          }
          if (state is CreateCommentSuccess) {
            CommentCubit.get(context).commentEntities = null;
            CommentCubit.get(context).getComment(
              postId: widget.postId,
              clinicCode: widget.clinicCode,
            );
          }
          if (state is UpdateCommentSuccess) {
            CommentCubit.get(context).getComment(
              postId: widget.postId,
              clinicCode: widget.clinicCode,
            );
          }
        },
        builder: (context, state) {
          var cubit = CommentCubit.get(context);
          var squeakCubit = SqueakCubit.get(context);
          return Scaffold(
            key: scaffoldKey,
            appBar: buildAppBar(context, squeakCubit),
            body: RefreshIndicator(
              onRefresh: () async {
                // await Future.delayed(const Duration(seconds: 1));

                return cubit.getComment(
                  postId: widget.postId,
                  clinicCode: widget.clinicCode,
                );
              },
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Column(
                    children: [
                      if (cubit.commentEntities != null)
                        Expanded(
                          child: SuccessComment(
                            scaffoldKey: scaffoldKey,
                            commentController: commentController,
                            clinicCode: widget.clinicCode,
                            comments:
                                cubit.commentEntities!.commentDate.comments,
                          ),
                        ),
                      if (state is GetCommentSuccess)
                        const SizedBox(height: 70),
                      if (state is GetCommentLoading)
                        Expanded(
                          child: CommentWidget(
                            scaffoldKey: scaffoldKey,
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.editScreenTextFieldBaseColor
                              : ColorManager.sWhite,
                          border: Border.all(
                            width: .2,
                          ),
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (cubit.commentImage != null)
                              Card(
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                elevation: 5.0,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Stack(
                                  alignment: AlignmentDirectional.topEnd,
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          4.0,
                                        ),
                                        image: DecorationImage(
                                          image: FileImage(cubit.commentImage!),
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const CircleAvatar(
                                        radius: 20.0,
                                        child: Icon(
                                          Icons.close,
                                          size: 16.0,
                                        ),
                                      ),
                                      onPressed: () {
                                        cubit.removePostImage();
                                        HelperCubit.get(context).modelImage =
                                            null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            if (cubit.commentImage != null)
                              const SizedBox(
                                height: 12,
                              ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    cubit.getPostCamera();
                                  },
                                  icon: const Icon(IconlyLight.image),
                                ),
                                Expanded(
                                  child: TextFormField(
                                    cursorColor:
                                        CacheHelper.getData('isDark') == true
                                            ? ColorManager.sWhite
                                            : ColorManager.sBlack,
                                    style: TextStyle(
                                        color:
                                            (CacheHelper.getData('isDark')) ==
                                                    true
                                                ? ColorManager.sWhite
                                                : ColorManager.black_87),
                                    onChanged: (value) {
                                      commentController.text = value;
                                      setState(() {});
                                    },
                                    controller: commentController,
                                    decoration: InputDecoration(
                                      labelStyle: TextStyle(
                                          color:
                                              (CacheHelper.getData('isDark')) ==
                                                      true
                                                  ? ColorManager.sWhite
                                                  : ColorManager.black_87),
                                      focusColor: Colors.red,
                                      label: Text(S.of(context).addComment),
                                      suffixIcon: IconButton(
                                        onPressed: (commentController
                                                .text.isEmpty)
                                            ? null
                                            : () {
                                                // handling multi quick  press
                                                if (_commentUpLPloadInProgress) {
                                                  return;
                                                }
                                                if (commentController.text.isNotEmpty) {_commentUpLPloadInProgress = true;
                                                  cubit.createComment(
                                                    postId: widget.postId,
                                                    content: commentController.text,
                                                    petId: CacheHelper.getData(
                                                                'isPet') ==
                                                            true
                                                        ? CacheHelper.getData(
                                                            'activeId')
                                                        : null,
                                                    image: HelperCubit.get(
                                                                    context)
                                                                .modelImage ==
                                                            null
                                                        ? ''
                                                        : HelperCubit.get(
                                                                context)
                                                            .modelImage!
                                                            .data!,
                                                    parentId: null,
                                                  )
                                                      .then(
                                                    (value) {
                                                      HelperCubit.get(context)
                                                          .modelImage = null;
                                                      cubit.commentImage = null;
                                                      commentController.clear();
                                                    },
                                                  ).whenComplete(() {
                                                    _commentUpLPloadInProgress =
                                                        false;

                                                  });
                                                }
                                                commentController.clear();
                                              },
                                        icon: Icon(
                                          IconlyLight.send,
                                          color:
                                              (CacheHelper.getData('isDark')) ==
                                                      true
                                                  ? ColorManager.sWhite
                                                  : ColorManager.lightRed,
                                        ),
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  AppBar buildAppBar(BuildContext context, SqueakCubit cubit) {
    return AppBar(
      title: Text(
        S.of(context).comments,
        style: headLine.copyWith(
          color: (CacheHelper.getData('isDark')) == true
              ? ColorManager.sWhite
              : ColorManager.sBlack,
        ),
      ),
    );
  }
}
