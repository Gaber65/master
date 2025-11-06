import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/features/layout/layout.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';

import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/add_edit_beets_state.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../../../../../core/main_basic/main_basic.dart';
import '../../../../../core/network/helper/helper_cubit.dart';

import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/elevated_button.dart';
import '../../../../../core/widgets/toast_state.dart';
import '../../../../../generated/l10n.dart';
import '../../../../layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import '../controlls/cubit/add_edit_beets_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';

import 'my_pets.dart';

class EditPetDetail extends StatefulWidget {
  final PetsData petsData;

  const EditPetDetail({
    Key? key,
    required this.petsData,
  }) : super(key: key);

  @override
  _EditPetDetailState createState() => _EditPetDetailState();
}

class _EditPetDetailState extends State<EditPetDetail> {
  int selectID = 1;
  DateTime? currentDate = DateTime.now();
  var namePetController = TextEditingController();
  String? timeDate = DateTime.now().toString().substring(0, 10);

  @override
  void initState() {
    selectID = widget.petsData.gender;
    timeDate = widget.petsData.birthdate.toString().substring(0, 10);
    namePetController.text = widget.petsData.petName;
    super.initState();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime.now());
    if (pickedDate != null && pickedDate != currentDate) {
      setState(() {
        currentDate = pickedDate;
        timeDate = "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AddBeetsCubit>(),
      child: BlocConsumer<AddBeetsCubit, AddBeetsState>(
        listener: (context, state) {
          if (state is SqueakEditPetsSuccessState) {
            BreedsTypeCubit.get(context).getOwnerPits();
            Navigator.pushAndRemoveUntil(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 500),
                // Adjust the duration as needed
                pageBuilder: (_, __, ___) => const LayoutScreen(),
                transitionsBuilder: (_, animation, __, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1.0, 0.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
              ),
              (route) => false,
            );
          }
        },
        builder: (context, state) {
          var cubit = AddBeetsCubit.get(context);
          return Scaffold(
              resizeToAvoidBottomInset: false,
              appBar: AppBar(
                backgroundColor: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.myPetsBaseBlackColor
                    : Colors.white,
                elevation: 0,
                centerTitle: true,
                title: Text(
                  S.of(context).edit,
                  style: headLine.copyWith(
                      color: CacheHelper.getData('isDark') == true
                          ? ColorManager.sWhite
                          : ColorManager.sBlack),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(10),
                  child: BlocConsumer<HelperCubit, HelperState>(
                    builder: (context, state) {
                      if (state is ImageHelperLoading) {
                        return const LinearProgressIndicator();
                      } else {
                        return const SizedBox();
                      }
                    },
                    listener: (context, state) {},
                  ),
                ),
              ),
              body: _buildBody(cubit, context, state));
        },
      ),
    );
  }

  Widget _buildBody(AddBeetsCubit cubit, context, AddBeetsState state) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage: cubit.pitsImage == null
                      ? CachedNetworkImageProvider(
                              '$imageUrl${widget.petsData.imageName}')
                          as ImageProvider
                      : FileImage(cubit.pitsImage!),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 15,
                  ),
                  child: CircleAvatar(
                    radius: 15,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt_outlined),
                      iconSize: 15,
                      onPressed: () {
                        cubit.getPitsImage().then((value) {
                          print(
                              '=============================== response ============================');
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(S.of(context).generalInformation),
          const SizedBox(height: 20),
          TextFormField(
            style: TextStyle(
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.sWhite
                    : ColorManager.black_87),
            cursorColor: (CacheHelper.getData('isDark')) == true
                ? ColorManager.editScreenBaseBlueColors
                : ColorManager.sWhite,
            controller: namePetController,
            focusNode: FocusNode(),
            maxLines: 1,
            decoration: InputDecoration(
              fillColor: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenTextFieldBaseColor
                  : ColorManager.sWhite,
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenBaseBlueColors
                      : ColorManager.editScreenRed,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenBaseBlueColors
                      : ColorManager.editScreenRed,
                ),
              ),
              filled: true,
              hintText: '${S.of(context).petName}',
              suffixIcon: Icon(
                Icons.pets,
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.editScreenBaseBlueColors
                    : ColorManager.editScreenRed,
                size: 22.0,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(S.of(context).gender),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(child: buildSelect(isArabic() ? "ذكر" : 'Male', 1)),
              const SizedBox(
                width: 10,
              ),
              Expanded(child: buildSelect(isArabic() ? 'أنثى' : 'Female', 2)),
            ],
          ),
          const SizedBox(height: 8),
          Text(isArabic() ? 'تاريخ الميلاد' : 'date of birth'),
          const SizedBox(height: 20),
          buildSelectDate2(),
          const SizedBox(height: 20),
          BlocConsumer<HelperCubit, HelperState>(
            listener: (context, state) {
              // TODO: implement listener
            },
            builder: (context, state) {
              return ConditionalBuilder(
                condition: !cubit.isLoading,
                builder: (context) {
                  return Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(10)),
                        gradient: (CacheHelper.getData('isDark')) == true
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xff4895ef),
                                  Color(0xff3f37c9),
                                  Color(0xff4361ee)
                                ],
                              )
                            : null,
                        color: (CacheHelper.getData('isDark')) == true
                            ? null
                            : ColorManager.editScreenRed),
                    child: ElevatedButton(
                      onPressed: () {
                        cubit.isLoading = true;
                        if (cubit.pitsImage == null) {
                          cubit.editPets(
                            petName: namePetController.text,
                            gender: selectID,
                            birthdate: currentDate!.toString().substring(0, 10),
                            breedId: widget.petsData.breedId,
                            petId: widget.petsData.petId,
                            image: widget.petsData.imageName,
                          );
                        } else if (cubit.pitsImage != null) {
                          HelperCubit.get(context)
                              .getGlobalImage(
                            file: cubit.pitsImage!,
                            uploadPlace: UploadPlace().petsImages,
                          )
                              .then((value) {
                            cubit.editPets(
                              petName: namePetController.text,
                              gender: selectID,
                              birthdate:
                                  currentDate!.toString().substring(0, 10),
                              breedId: widget.petsData.breedId,
                              petId: widget.petsData.petId,
                              image: HelperCubit.get(context).modelImage == null
                                  ? widget.petsData.imageName
                                  : HelperCubit.get(context).modelImage!.data!,
                            );
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: Text(
                        S.of(context).save,
                        style: const TextStyle(
                          color: ColorManager.sWhite,
                        ),
                      ),
                    ),
                  );
                },
                fallback: (context) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget buildSelect(title, id) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectID = id;
        });
      },
      child: Container(
        height: 50,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed),
          color: selectID == id
              ? (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed
              : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(12.0)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'medium',
            fontSize: 14,
            color: selectID == id
                ? Colors.white
                : (CacheHelper.getData('isDark')) == true
                    ? ColorManager.editScreenBaseBlueColors
                    : ColorManager.sBlack,
          ),
        ),
      ),
    );
  }

  Widget buildSelectDate2() {
    return InkWell(
      onTap: () => _selectDate(context),
      child: TextFormField(
        enabled: false,
        focusNode: FocusNode(),
        maxLines: 1,
        decoration: InputDecoration(
            hintStyle: TextStyle(
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.sWhite
                    : ColorManager.black_87),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenBaseBlueColors
                      : ColorManager.editScreenRed),
            ),
            filled: true,
            hintText: timeDate!,
            suffixIcon: Icon(Icons.calendar_month,
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.editScreenBaseBlueColors
                    : ColorManager.editScreenRed)),
      ),
    );
  }
}
