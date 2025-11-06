import 'dart:async';
import 'package:drop_down_search_field/drop_down_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/beeds_type_data.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/species_entities.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/add_edit_beets_state.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../../../../../core/network/helper/helper_cubit.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/elevated_button.dart';
import '../../../../../core/widgets/toast_state.dart';
import '../../../../../generated/l10n.dart';
import '../../../../layout/layout.dart';
import '../controlls/cubit/add_edit_beets_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';

class AddPetDetail extends StatefulWidget {
  String dropdownValueSpecies;
  String species;
  String pathImage;

  AddPetDetail({
    Key? key,
    required this.dropdownValueSpecies,
    required this.pathImage,
    required this.species,
  }) : super(key: key);

  @override
  AddPetDetailState createState() => AddPetDetailState();
}

class AddPetDetailState extends State<AddPetDetail> {
  int selectID = 1;
  String dropdownValueBreed = '';
  String? dropdownIdBreed;

  DateTime currentDate = DateTime.now();
  var namePetController = TextEditingController();
  List<SpeciesData> speciesDataList = [];
  List<BreadData> breadData = [];
  String? timeDate = DateTime.now().toString().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<AddBeetsCubit>()
        ..getBreedBySpeciesId(speciesId: widget.species)
        ..getAllSpecies(),
      child: BlocConsumer<AddBeetsCubit, AddBeetsState>(
        listener: (context, state) {
          if (state is SqueakAddPetsSuccessState) {
            if (state.addNewPetData.success) {
              BreedsTypeCubit.get(context).getOwnerPits();
              AddBeetsCubit.get(context).pitsImage = null;
              namePetController.clear();

              showToast(
                context: context,
                text: state.addNewPetData.message,
                state: ToastState.success,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LayoutScreen(),
                ),
              );
            } else {
              showToast(
                context: context,
                text: state.addNewPetData.errors!.values.first[0],
                state: ToastState.error,
              );
            }
          }
        },
        builder: (context, state) {
          var cubit = AddBeetsCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              elevation: 0,
              centerTitle: true,
              title: Text(
                S.of(context).addPet,
                style: headLine.copyWith(
                    color: CacheHelper.getData('isDark') == true
                        ? ColorManager.sWhite
                        : ColorManager.sBlack),
              ),
            ),
            body: SingleChildScrollView(
              child: _buildBody(
                cubit,
                context,
                state,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    AddBeetsCubit cubit,
    context,
    AddBeetsState state,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: cubit.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: cubit.pitsImage == null
                        ? CachedNetworkImageProvider(widget.pathImage)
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
                          cubit.getPitsImage();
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
            //pet name
            TextFormField(
              cursorColor: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.sWhite
                  : ColorManager.black_87,
              style: TextStyle(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.sWhite
                      : ColorManager.black_87),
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
                hintStyle: TextStyle(
                    color: (CacheHelper.getData('isDark')) == true
                        ? ColorManager.sWhite
                        : ColorManager.black_87),
                hintText: S.of(context).petName,
                suffixIcon: Icon(
                  Icons.pets,
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenBaseBlueColors
                      : ColorManager.editScreenRed,
                  size: 22.0,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.of(context).breed),
                    const SizedBox(
                      height: 18,
                    ),
                    // breed dropdown menu
                    (cubit.breedSpecies != null)
                        ? SizedBox(
                            width: MediaQuery.of(context).size.width / 2,
                            child: buildDropDownBreed(
                              cubit.breedSpecies!.data!,
                            ),
                          )
                        : Container(
                            width: MediaQuery.of(context).size.width / 2,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusDirectional.circular(8),
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenTextFieldBaseColor
                                  : ColorManager.lightRed2,
                            ),
                          ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.of(context).species),
                    const SizedBox(
                      height: 18,
                    ),
                    (cubit.speciesEntities != null)
                        ? buildDropDownSpeciesAdd(
                            cubit.speciesEntities!.data!, context)
                        : Container(
                            width: MediaQuery.of(context).size.width / 3,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusDirectional.circular(8),
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenTextFieldBaseColor
                                  : ColorManager.lightRed2,
                            ),
                          ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 8),
            Text(S.of(context).gender),
            const SizedBox(height: 8),
            // male female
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
            const SizedBox(height: 30),
            BlocConsumer<HelperCubit, HelperState>(
              listener: (context, state) {},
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
                          validation(
                            cubit,
                            context,
                          );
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
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null && pickedDate != currentDate) {
      setState(() {
        currentDate = pickedDate;
        timeDate = "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
      });
    }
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

  Widget buildDropDownSpecies(List<SpeciesData> speciesData, context) {
    return Container(
      width: MediaQuery.of(context).size.width / 3,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: !BreedsTypeCubit.get(context).isDark
            ? Colors.black12
            : Colors.white10,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: DropdownButton<SpeciesData>(
          underline: const SizedBox(),
          borderRadius: BorderRadius.circular(8),
          dropdownColor: !BreedsTypeCubit.get(context).isDark
              ? Colors.white
              : Colors.grey.shade900,
          iconSize: 18,
          iconEnabledColor: Colors.black,
          hint: Text(widget.dropdownValueSpecies),
          onChanged: (newValue) {
            setState(
              () {
                widget.dropdownValueSpecies = newValue!.enType;
                widget.species = newValue.id;
                AddBeetsCubit.get(context).breedSpecies!.data!.clear();
                AddBeetsCubit.get(context)
                    .getBreedBySpeciesId(speciesId: newValue.id);
              },
            );
          },
          items: speciesData.map((SpeciesData value) {
            return DropdownMenuItem<SpeciesData>(
              value: value,
              child: Text(
                value.enType,
                style: FontStyle().textStyle(
                  context: context,
                  color: !BreedsTypeCubit.get(context).isDark
                      ? Colors.black
                      : Colors.white,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget buildDropDownSpeciesAdd(List<SpeciesData> speciesData, context) {
    return Container(
      width: MediaQuery.of(context).size.width / 3,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: (CacheHelper.getData('isDark')) == true
            ? ColorManager.editScreenTextFieldBaseColor
            : ColorManager.lightRed2,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: DropdownButton<SpeciesData>(
          underline: const SizedBox(),
          borderRadius: BorderRadius.circular(8),
          dropdownColor: (CacheHelper.getData('isDark')) == true
              ? ColorManager.editScreenTextFieldBaseColor
              : ColorManager.lightRed2,
          iconSize: 18,
          iconEnabledColor: BreedsTypeCubit.get(context).isDark
              ? ColorManager.sWhite
              : Colors.black,
          hint: Text(
            widget.dropdownValueSpecies,
            style: TextStyle(
                color: BreedsTypeCubit.get(context).isDark
                    ? ColorManager.sWhite
                    : ColorManager.black_87),
          ),
          onChanged: (newValue) {
            setState(
              () {
                widget.dropdownValueSpecies = newValue!.enType;
                widget.species = newValue.id;
                AddBeetsCubit.get(context).breedSpecies!.data!.clear();
                AddBeetsCubit.get(context)
                    .getBreedBySpeciesId(speciesId: newValue.id);
              },
            );
          },
          items: speciesData.map((SpeciesData value) {
            return DropdownMenuItem<SpeciesData>(
              value: value,
              child: Text(
                value.enType,
                style: FontStyle().textStyle(
                  context: context,
                  color: !BreedsTypeCubit.get(context).isDark
                      ? Colors.black
                      : Colors.white,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  final TextEditingController _dropdownSearchFieldController =
      TextEditingController();

  SuggestionsBoxController suggestionBoxController = SuggestionsBoxController();

  Widget buildDropDownBreed(List<BreadData> breedData) {
    List<BreadData> getSuggestions(String query) {
      List<BreadData> matches = [];
      matches.addAll(breedData);

      matches.retainWhere(
          (s) => s.enType.toLowerCase().contains(query.toLowerCase()));
      return matches;
    }

    return Container(
      width: MediaQuery.of(context).size.width / 2,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: (CacheHelper.getData('isDark')) == true
            ? ColorManager.editScreenTextFieldBaseColor
            : ColorManager.lightRed2,
      ),
      child: DropDownSearchFormField(
suggestionsBoxDecoration: SuggestionsBoxDecoration(
  borderRadius: BorderRadius.circular(10),
  color:(CacheHelper.getData('isDark')) == true
      ? ColorManager.editScreenTextFieldBaseColor
      : ColorManager.lightRed2,
),
        textFieldConfiguration: TextFieldConfiguration(
          cursorColor:
          (CacheHelper.getData('isDark')) == true
          ? ColorManager.sWhite
          : ColorManager.black_87,
          style: TextStyle(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.sWhite
                  : ColorManager.black_87),
          decoration: InputDecoration(
            fillColor: (CacheHelper.getData('isDark')) == true
                ? ColorManager.editScreenTextFieldBaseColor
                : ColorManager.lightRed2,
            hintText: S.of(context).addPetChoose,
            // labelText: 'dropdownValueBreed',
            hintStyle: FontStyle().textStyle(
                context: context,
                color: BreedsTypeCubit.get(context).isDark
                    ? ColorManager.sWhite
                    : ColorManager.black_87,
                fontSize: 18,
                fontWeight: FontWeight.normal),
            filled: true,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
          ),
          controller: _dropdownSearchFieldController,
        ),
        suggestionsCallback: (pattern) {
          return getSuggestions(pattern);
        },
        itemBuilder: (context, BreadData suggestion) {
          return Container(
            color: BreedsTypeCubit.get(context).isDark
                ? ColorManager.gGrey
                : const Color(0xfff6cacc),
            child: ListTile(
              title: Text(suggestion.enType),
            ),
          );
        },
        // itemSeparatorBuilder: (context, index) {
        //   return const Divider();
        // },
        transitionBuilder: (context, suggestionsBox, controller) {
          return suggestionsBox;
        },
        onSuggestionSelected: (BreadData suggestion) {
          _dropdownSearchFieldController.text = suggestion.enType;

          dropdownIdBreed = suggestion.id;
          print(dropdownIdBreed);
        },
        suggestionsBoxController: suggestionBoxController,
        validator: (value) => value!.isEmpty ? 'Please select a breed' : null,
        onSaved: (value) => dropdownValueBreed = value!,
        displayAllSuggestionWhenTap: true,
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
              color: CacheHelper.getData('isDark') == true
                  ? ColorManager.sWhite
                  : ColorManager.black_87),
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
          disabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed,
            ),
          ),
          filled: true,
          hintText: timeDate!,
          suffixIcon: Icon(
            Icons.calendar_month,
            color: (CacheHelper.getData('isDark')) == true
                ? ColorManager.editScreenBaseBlueColors
                : ColorManager.editScreenRed,
            size: 22.0,
          ),
        ),
      ),
    );
  }

  validation(AddBeetsCubit cubit, BuildContext context) {
    if (namePetController.text.isEmpty || dropdownIdBreed == null) {
      showToast(
        context: context,
        text: namePetController.text.isEmpty
            ? "The pet name is required"
            : "Type of breed is required",
        state: ToastState.error,
      );
    } else {
      if (cubit.pitsImage != null) {
        cubit.isLoading = true;
        HelperCubit.get(context)
            .getGlobalImage(
          file: cubit.pitsImage!,
          uploadPlace: UploadPlace().petsImages,
        )
            .then((value) {
          cubit.addPets(
            petName: namePetController.text,
            gender: selectID,
            birthdate: currentDate.toString().substring(0, 10),
            breedId: dropdownIdBreed!,
            image: HelperCubit.get(context).modelImage!.data ?? '',
          );
        });
      } else {
        showToast(
          context: context,
          text: "The pet image is required",
          state: ToastState.error,
        );
      }
    }
  }
}
