import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/service/service_locator.dart';
import 'package:squeak/core/themes/colors.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/single_tone_class.dart';
import 'package:squeak/core/widgets/video_detail.dart';
import 'package:squeak/features/comment/presentation/pages/comment.dart';
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';
import 'package:squeak/features/layout/presentation/components/image_post_detail.dart';
import 'package:squeak/features/layout/presentation/controller/post_cubit/post_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/home/home.dart';

class NewPostScreen extends StatefulWidget {
  NewPostScreen({super.key});

  @override
  State<NewPostScreen> createState() => _NewPostScreenState();
}

class _NewPostScreenState extends State<NewPostScreen> {
  final String id = CacheHelper.getData('postNoID') ?? 'empty';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PostCubit>()..getPostsForNotification(),
      child: BlocConsumer<PostCubit, PostState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(),
            body: Column(
              // mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (state is GetPostLoadingState)
                  const Center(child: CircularProgressIndicator()),
                if (state is GetPostNotificationSuccessState)
                  if (context.read<PostCubit>().post != null)
                    //start point for change post style 1
                    BuildPostItem(

                      postItem:DataContainer().getData(),
                      clinicPost: DataContainer().getData().clinic!,
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
class BuildPostItem extends StatefulWidget {
  const BuildPostItem({
    super.key,
    required this.clinicPost,
    required this.postItem,
  });

  final dynamic clinicPost;
  final NotificationPostEntity postItem;

  @override
  State<BuildPostItem> createState() => _BuildPostItemState();
}

class _BuildPostItemState extends State<BuildPostItem> {
  final bool isRTL = false;

  @override
  Widget build(BuildContext context) {
    print('$imageUrl${widget.postItem.video}');
    // container which contains post parts
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      decoration: BoxDecoration(
        boxShadow: CacheHelper.getData('isDark') == true
            ? const [
          BoxShadow(
            color: ColorManager.myPetsShadowLightColor,
            blurRadius: 15,
            offset: Offset(-4, -4),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: ColorManager.myPetsShadowDarkColor,
            blurRadius: 15,
            offset: Offset(4, 4),
            spreadRadius: 1,
          ),
        ]
            : const [
          BoxShadow(
            color: borderShadowColor,
            blurRadius: 20,
          )
        ],
        borderRadius: const BorderRadius.all(
          Radius.circular(12),
        ),
        color: CacheHelper.getData('isDark') == true
            ? ColorManager.homeBaseBlackColor
            : ColorManager.homeWhite,
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      margin: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 8.0,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // head of post (ing + name + time)
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: CacheHelper.getData('isDark') == true
                        ? const [
                      BoxShadow(
                        color: ColorManager.myPetsShadowLightColor,
                        blurRadius: 15,
                        offset: Offset(-4, -4),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: ColorManager.myPetsShadowDarkColor,
                        blurRadius: 15,
                        offset: Offset(4, 4),
                        spreadRadius: 1,
                      ),
                    ]
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: 30.0,
                    backgroundImage: CachedNetworkImageProvider(
                      '$imageUrl${widget.clinicPost.image}',
                    ),
                  ),
                ),
                const SizedBox(
                  width: 15.0,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.clinicPost.name,
                        style: CacheHelper.getData('isDark') == true
                            ? title1.copyWith(
                          fontSize: 19,
                          color: ColorManager.sWhite,
                        )
                            : title1.copyWith(
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(
                        width: 5.0,
                      ),

                    ],
                  ),
                ),
                const SizedBox(
                  width: 15.0,
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            if (widget.postItem.title.length < 100)
              Text(

                widget.postItem.title,
                style: CacheHelper.getData('isDark') == true
                    ? title2.copyWith(fontSize: 14, color: ColorManager.sWhite)
                    : title2.copyWith(fontSize: 14),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            const SizedBox(
              height: 12,
            ),
            if (widget.postItem.image != null && widget.postItem.image != '')
              InkWell(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) {
                      return ImagePostDetail(
                        image: "$imageUrl${widget.postItem.image}",
                        title: widget.postItem.content,
                      );
                    },
                  ));
                },
                child: Container(
                  height: 250.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "$imageUrl${widget.postItem.image}",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

            if (widget.postItem.video != null && widget.postItem.video != '')
              VideoStringApp(
                video: "$imageUrl${widget.postItem.video}",
              ),
            if (widget.postItem.image != null &&
                widget.postItem.image !=
                    'http://squeak101-001-site1.itempurl.com/postImages')
              const SizedBox(
                height: 12,
              ),
            const SizedBox(
              width: 15.0,
            ),
            //Display reaction and comment count
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   crossAxisAlignment: CrossAxisAlignment.end,
            //   children: [
            //     // reaction count
            //     InkWell(
            //       onTap: () {
            //         Navigator.push(
            //           context,
            //           MaterialPageRoute(
            //               builder: (context) => const ReactionScreen()),
            //         );
            //       },
            //       child: Row(
            //         crossAxisAlignment: CrossAxisAlignment.end,
            //         children: [
            //           Container(
            //             width: MediaQuery.of(context).size.width * 0.08,
            //             child: const Stack(
            //               alignment: Alignment.topLeft,
            //               children: [
            //                 Text(
            //                   '😄',
            //                   style: TextStyle(fontSize: 20),
            //                 ),
            //                 Positioned(
            //                   left: 9,
            //                   child: Text(
            //                     '😔',
            //                     style: TextStyle(fontSize: 20),
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //           Text(
            //             '24',
            //             style: Theme.of(context).textTheme.bodyMedium,
            //           ),
            //         ],
            //       ),
            //     ),
            //     //comment count
            //     Row(
            //       children: [
            //         Text('${widget.postItem.numberOfComments} Comment'),
            //       ],
            //     )
            //   ],
            // ),
            const Divider(
              thickness: 1,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommentScreen(
                          postId: widget.postItem.id,
                          clinicCode: widget.postItem.clinic!.code!,
                        ),
                      ),
                    );
                  },
                  // ignore: prefer_const_constructors
                  child: Icon(Icons.chat_bubble_outline),
                ),
                Text(
                  ' ${widget.postItem.numberOfComments}',
                  style: line4.copyWith(
                      color: (CacheHelper.getData('isDark')) == true
                          ? ColorManager.sWhite
                          : ColorManager.sBlack),
                ),
                // const SizedBox(
                //   width: 20,
                // ),
                // Row(
                //   children: [
                //     Stack(
                //       children: [
                //         InkWell(
                //           onTap: () {
                //             setState(() {
                //               _diplayReaction = true;
                //             });
                //           },
                //           child: const Text('😄 7'),
                //         ),
                //       ],
                //     ),
                //     const SizedBox(
                //       width: 10,
                //     ),
                //     const Text('😔 4'),
                //   ],
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

