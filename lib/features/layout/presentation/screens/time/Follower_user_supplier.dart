import 'dart:convert';

import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/clinic/clinic_cubit/clinic_cubit.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../../../../../generated/l10n.dart';
import '../../../data/models/get_follower_clinic_model.dart';
import '../../../domain/entites/clinic/all_clinics_entities.dart';
import '../../../domain/entites/clinic/speciality_entities.dart';
import '../clinic/follow_clinic/clinic_follower.dart';
import '../nav/specialistInfoPage.dart';

class FollowerScreen extends StatelessWidget {
  const FollowerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClinicCubit, ClinicState>(
      
      listener: (context, state) {
        if (state is SqueakUnFollowSuccessState) {
          if (state.unFollowClinicEntities.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'unfollow successfully',
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.unFollowClinicEntities.message.toString()),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        var cubit = ClinicCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              S.of(context).yourClinic,
              style: headLine.copyWith(
              color: CacheHelper.getData('isDark') == true
              ? ColorManager.sWhite
                  : ColorManager.sBlack),
            ),
            centerTitle: false,
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(5),
                child: (state is SqueakUnFollowLoadingState)
                    ? const LinearProgressIndicator()
                    : const SizedBox()),
          ),
          body: BlocConsumer<ClinicCubit, ClinicState>(
            listener: (context, state) {
              // TODO: implement listener
            },
            builder: (context, state) {
              if (cubit.clinicFollowersEntities == null) {
                //shimmer
                if (CacheHelper.getData('usersFollowers') == null) {
                  return FadeIn(
                    duration: const Duration(milliseconds: 400),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey.shade700,
                      highlightColor: Colors.grey.shade600,
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Container(
                            height: 60,
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            decoration: BoxDecoration(
                              color: !BreedsTypeCubit.get(context).isDark
                                  ? Colors.blue.shade50
                                  : Colors.black,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        },
                        itemCount: 10,
                      ),
                    ),
                  );
                } else {
                  String stringToJason = CacheHelper.getData('usersFollowers');
                  print('mohammed');
                  print(stringToJason);
                  ClinicFollowersModel postsJason =
                      ClinicFollowersModel.fromJson(json.decode(stringToJason));
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return buildDetailsContent(
                        entities: postsJason.data!.clinics[index].clinic,
                        cubit: cubit,
                        specialitiesData: postsJason
                            .data!.clinics[index].clinic.speciality[0],
                        context: context,
                        index: index,
                      );
                    },
                    itemCount: postsJason.data!.clinics.length,
                  );
                }
              } else if (cubit.clinicFollowersEntities!.data!.clinics.isEmpty) {
                print('cubit.clinicFollowersEntities!.data!.clinics.isEmpty');

                return Center(
                  child: CachedNetworkImage(
                    imageUrl:
                        'https://img.freepik.com/free-vector/social-media-isometric-concept-with-notification-icons-smartphone-characters-followers_1284-63085.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.2.131510781.1692744483&semt=ais',
                  ),
                );
              } else {
                print(
                    'cubit.clinicFollowersEntities!.data!.clinics.isNotEmpty');

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    print('clinc$index:${cubit
                        .clinicFollowersEntities!.data!.clinics[index].clinic.clinicId}');

                    return buildDetailsContent(
                      entities: cubit
                          .clinicFollowersEntities!.data!.clinics[index].clinic,
                      cubit: cubit,
                      specialitiesData: cubit.clinicFollowersEntities!.data!
                          .clinics[index].clinic.speciality[0],
                      context: context,
                      index: index,
                    );
                  },
                  itemCount:
                      cubit.clinicFollowersEntities!.data!.clinics.length,
                );
              }
            },
          ),
        );
      },
    );
  }

  Widget buildDetailsContent({
    required Clinics entities,
    required ClinicCubit cubit,
    required SpecialitiesData specialitiesData,
    required BuildContext context,
    required int index,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: ShapeDecoration(
          color: CacheHelper.getData('isDark')== true
              ? ColorManager.followersBaseBlackColor
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 0),
              spreadRadius: 0,
            )
          ],
        ),
        child:  InkWell(
          onTap: () {
            print('00000000000000000000000======>${clintId}');

            if (CacheHelper.getData('role') == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SpecialistInfoPage(
                    nameDoctor: entities.name,
                    clinics: entities,
                  ),
                ),
              );
            }

            if (entities.admin!.id == clintId &&
                CacheHelper.getData('role') == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ClinicFollower(
                    clinicId: entities.clinicId,
                    clinics: entities,
                  ),
                ),
              );
            } else if (SqueakCubit.get(context).profile!.data!.role == 2 &&
                entities.admin!.id != clintId) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SpecialistInfoPage(
                    nameDoctor: entities.name,
                    clinics: entities,
                  ),
                ),
              );
            }
          },

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entities.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'bold', fontSize: 15),
                  ),
                  const Spacer(),
                  Text(
                    specialitiesData.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'bold', fontSize: 15),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    backgroundImage: CachedNetworkImageProvider(
                        '$imageUrl${entities.image}'),
                    radius: 20,
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  const Icon(
                    Icons.location_city,
                    size: 14,
                  ),
                  const SizedBox(
                    width: 2,
                  ),
                  Expanded(
                    child: Text(
                      '${entities.location} , ${entities.city}  , ${entities.address} ',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 12, fontFamily: 'bold'),
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.redAccent,
                    radius: 15,
                    child: OfflineWidget(
                      onlineChild: IconButton(
                        iconSize: 15,
                        onPressed: () {
                          cubit.postUnFollowClinics(
                              clinicId: entities.clinicId);
                          //update clinicsUerFollow
                          List  data  = json.decode(CacheHelper.getData('clinicsCodes ${CacheHelper.getData('clintId')}'));
                          data.remove(entities.code);
                          CacheHelper.saveData(key: 'clinicsCodes ${CacheHelper.getData('clintId')}', value: json.encode(data));

                        },

                        icon: const Icon(Icons.person_add_disabled),
                      ),
                      offlineChild: IconButton(
                        iconSize: 15,
                        onPressed: () {
                          OfflineWidget.showOfflineWidget(context);
                        },
                        icon: const Icon(Icons.person_add_disabled),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        )

        // OfflineWidget(
        //   onlineChild:  InkWell(
        //     onTap: () {
        //       print('00000000000000000000000======>${clintId}');
        //
        //       if (CacheHelper.getData('role') == 1) {
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(
        //             builder: (context) => SpecialistInfoPage(
        //               nameDoctor: entities.name,
        //               clinics: entities,
        //             ),
        //           ),
        //         );
        //       }
        //
        //       if (entities.admin!.id == clintId &&
        //           CacheHelper.getData('role') == 2) {
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(
        //             builder: (context) => ClinicFollower(
        //               clinicId: entities.clinicId,
        //               clinics: entities,
        //             ),
        //           ),
        //         );
        //       } else if (SqueakCubit.get(context).profile!.data!.role == 2 &&
        //           entities.admin!.id != clintId) {
        //         Navigator.push(
        //           context,
        //           MaterialPageRoute(
        //             builder: (context) => SpecialistInfoPage(
        //               nameDoctor: entities.name,
        //               clinics: entities,
        //             ),
        //           ),
        //         );
        //       }
        //     },
        //
        //     child: Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Row(
        //           children: [
        //             Text(
        //               entities.name,
        //               overflow: TextOverflow.ellipsis,
        //               style: const TextStyle(fontFamily: 'bold', fontSize: 15),
        //             ),
        //             const Spacer(),
        //             Text(
        //               specialitiesData.name,
        //               overflow: TextOverflow.ellipsis,
        //               style: const TextStyle(fontFamily: 'bold', fontSize: 15),
        //             ),
        //             const Spacer(),
        //             CircleAvatar(
        //               backgroundImage: CachedNetworkImageProvider(
        //                   '$imageUrl${entities.image}'),
        //               radius: 20,
        //             ),
        //           ],
        //         ),
        //         const SizedBox(
        //           height: 20,
        //         ),
        //         Row(
        //           children: [
        //             const Icon(
        //               Icons.location_city,
        //               size: 14,
        //             ),
        //             const SizedBox(
        //               width: 2,
        //             ),
        //             Expanded(
        //               child: Text(
        //                 '${entities.location} , ${entities.city}  , ${entities.address} ',
        //                 overflow: TextOverflow.ellipsis,
        //                 maxLines: 1,
        //                 style: const TextStyle(fontSize: 12, fontFamily: 'bold'),
        //               ),
        //             ),
        //             CircleAvatar(
        //               backgroundColor: Colors.redAccent,
        //               radius: 15,
        //               child: OfflineWidget(
        //                 onlineChild: IconButton(
        //                   iconSize: 15,
        //                   onPressed: () {
        //                     cubit.postUnFollowClinics(
        //                         clinicId: entities.clinicId);
        //                   },
        //                   icon: const Icon(Icons.person_add_disabled),
        //                 ),
        //                 offlineChild: IconButton(
        //                   iconSize: 15,
        //                   onPressed: () {
        //                     OfflineWidget.showOfflineWidget(context);
        //                   },
        //                   icon: const Icon(Icons.person_add_disabled),
        //                 ),
        //               ),
        //             ),
        //           ],
        //         ),
        //       ],
        //     ),
        //   ),
        //   offlineChild:  InkWell(
        //     onTap: () {
        //       OfflineWidget.showOfflineWidget(context);
        //
        //     },
        //     child: Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Row(
        //           children: [
        //             Text(
        //               entities.name,
        //               overflow: TextOverflow.ellipsis,
        //               style: const TextStyle(fontFamily: 'bold', fontSize: 15),
        //             ),
        //             const Spacer(),
        //             Text(
        //               specialitiesData.name,
        //               overflow: TextOverflow.ellipsis,
        //               style: const TextStyle(fontFamily: 'bold', fontSize: 15),
        //             ),
        //             const Spacer(),
        //             CircleAvatar(
        //               backgroundImage: CachedNetworkImageProvider(
        //                   '$imageUrl${entities.image}'),
        //               radius: 20,
        //             ),
        //           ],
        //         ),
        //         const SizedBox(
        //           height: 20,
        //         ),
        //         Row(
        //           children: [
        //             const Icon(
        //               Icons.location_city,
        //               size: 14,
        //             ),
        //             const SizedBox(
        //               width: 2,
        //             ),
        //             Expanded(
        //               child: Text(
        //                 '${entities.location} , ${entities.city}  , ${entities.address} ',
        //                 overflow: TextOverflow.ellipsis,
        //                 maxLines: 1,
        //                 style: const TextStyle(fontSize: 12, fontFamily: 'bold'),
        //               ),
        //             ),
        //             CircleAvatar(
        //               backgroundColor: Colors.redAccent,
        //               radius: 15,
        //               child: OfflineWidget(
        //                 onlineChild: IconButton(
        //                   iconSize: 15,
        //                   onPressed: () {
        //                     cubit.postUnFollowClinics(
        //                         clinicId: entities.clinicId);
        //                   },
        //                   icon: const Icon(Icons.person_add_disabled),
        //                 ),
        //                 offlineChild: IconButton(
        //                   iconSize: 15,
        //                   onPressed: () {
        //                     OfflineWidget.showOfflineWidget(context);
        //                   },
        //                   icon: const Icon(Icons.person_add_disabled),
        //                 ),
        //               ),
        //             ),
        //           ],
        //         ),
        //       ],
        //     ),
        //   ),
        // ),
      ),
    );
  }
}
