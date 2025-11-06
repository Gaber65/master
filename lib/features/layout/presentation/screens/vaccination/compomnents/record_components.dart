import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconly/iconly.dart';
import 'package:intl/intl.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/resources/color_manager.dart';
import '../../../../../../core/service/service_locator.dart';
import '../../../../../../core/widgets/elevated_button.dart';
import '../../../../../../generated/l10n.dart';
import '../../../../../setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';
import '../../../../../setting/update_profile/domain/entities/vac_pet_entities.dart';
import '../pet_vaccination.dart';
import '../vac_cubit/vaccination_cubit.dart';

import '../../../../../../core/widgets/components/styles.dart';

Widget buildTaskItem({
  required PetVacEntitiesData model,
  required context,
  required index,
  required BuildContext contextBloc,
  required PetsData petModel,
  required VaccinationCubit cubit,
}) {
  TextEditingController commentController = TextEditingController();
  cubit.value = model.status;
  commentController.text = model.comment;

  return Dismissible(
    key: UniqueKey(),
    background: Padding(
      padding: const EdgeInsets.all(18.0),
      child: Container(
        color: appColorBtn,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Icon(
                Icons.delete,
                color: Colors.white,
              ),
              Text(
                " Delete",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.right,
              ),
              SizedBox(
                width: 20,
              ),
            ],
          ),
        ),
      ),
    ),
    onDismissed: (direction) {
      print(model.vaccinationId);
      VaccinationCubit.get(context).deleteDate(
        id: model.vaccinationId,
      );
    },
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Container(

       decoration: BoxDecoration(
         color:
         (CacheHelper.getData('isDark')) == true
             ? ColorManager.myPetsBaseBlackColor
             : null,
           boxShadow:
               CacheHelper.getData('isDark') == true
                   ? const [
                       BoxShadow(
                         color: ColorManager
                             .myPetsShadowLightColor,
                         blurRadius: 15,
                         offset: Offset(-4, -4),
                         spreadRadius: 1,
                       ),
                       BoxShadow(
                         color: ColorManager
                             .myPetsShadowDarkColor,
                         blurRadius: 15,
                         offset: Offset(4, 4),
                         spreadRadius: 1,
                       ),
                     ]
                   : null,
       borderRadius: BorderRadius.circular(12),
       ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: const BoxDecoration(),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .2,
                      child: Text(
                        petModel.petName,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontFamily: 'bold', fontSize: 15),
                      ),
                    ),
                    Text(
                      '⏱ ${model.vacDate}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontFamily: 'bold'),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .2,
                      child: Text(
                        model.vaccination.vaccinationName,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontFamily: 'bold', fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 1.5,
                      child: Text(
                        model.comment,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style:
                            const TextStyle(fontFamily: 'bold', fontSize: 15),
                      ),
                    ),
                    const Spacer(),
                    CircleAvatar(
                      backgroundColor:
                      (CacheHelper.getData('isDark')) == true
                          ? ColorManager.profileBaseBlueColors
                          : appColorBtn,
                      child: IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return editMethod4(
                                cubit: cubit,
                                index: index,
                                model: model,
                                commentController: commentController,
                                petModel: petModel,
                              );
                            },
                          );
                        },
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.white,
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
    ),
  );
}

class editMethod4 extends StatefulWidget {
  const editMethod4({
    super.key,
    required this.cubit,
    required this.index,
    required this.model,
    required this.commentController,
    required this.petModel,
  });

  final VaccinationCubit cubit;

  final PetVacEntitiesData model;
  final int index;

  final TextEditingController commentController;

  final PetsData petModel;

  @override
  State<editMethod4> createState() => _editMethod4State();
}

class _editMethod4State extends State<editMethod4> {
  DateTime currentDateItem = DateTime.now();

  @override
  void initState() {
    // Parse the date string into a DateTime object
    DateTime date = DateFormat("M/d/yyyy").parse(widget.model.vacDate);
    print(date);
    print(widget.model.vacDate);
    // Assign the parsed DateTime object to currentDateItem
    currentDateItem = date;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "Edit Your Pet Service",
        style: FontStyle()
            .textStyle(context: context, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Change vac status ',
                  style: FontStyle().textStyle(
                    context: context,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Spacer(),
                Switch(
                  value: widget.cubit.value!,
                  onChanged: (value) {
                    widget.cubit.value = value;
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadiusDirectional.circular(8),
                color: Colors.grey.shade200,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(widget.model.vaccination.vaccinationName),
              ),
            ),
            const SizedBox(height: 5),
            buildSelectVac(context, widget.cubit),
            const SizedBox(height: 5),
            textField(
              S.of(context).addComment,
              IconlyLight.message,
              widget.commentController,
              'Please add Comment',
              maxLines: 1,
            ),
            const SizedBox(height: 30),
            MyElevatedButton(
              onPressed: () {
                print(widget.commentController.text);
                print(widget.model.petId);
                print(widget.model.vacDate);
                print(widget.model.vaccination.id);
                print(widget.model.vaccinationId);
                print(widget.cubit.value!);

                widget.cubit.updateDate(
                  comments: widget.commentController.text,
                  context: context,
                  vaccinationName: widget.model.vaccination.vaccinationName,
                  petId: widget.petModel.petId,
                  index: widget.index,
                  data: currentDateItem.toString().substring(0, 10),
                  id: widget.model.vaccinationId,
                  vaccinationTypeId: widget.model.vaccination.id,
                  statues: widget.cubit.value!,
                );
              },
              colors: Colors.red,
              text: 'Update',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> selectDate(
    BuildContext context,
  ) async {
    DateTime tomorrowDateItem = currentDateItem.add(const Duration(days: 1));

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: tomorrowDateItem,
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
    );
    if (pickedDate != null && pickedDate != currentDateItem) {
      currentDateItem = pickedDate;
      setState(() {});
    }
  }

  Widget buildSelectVac(context, VaccinationCubit cubit) {
    return GestureDetector(
      onTap: () {
        selectDate(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadiusDirectional.circular(8),
          color: Colors.grey.shade200,
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 8,
            right: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                currentDateItem.toString().substring(0, 10),
              ),
              const Icon(IconlyBold.calendar, color: appColorBtn)
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildConditional({
  required List<PetVacEntitiesData> model,
  required context,
  required BuildContext contextBloc,
  required VaccinationCubit cubit,
  required PetsData petModel,
}) {
  return ConditionalBuilder(
      condition: model.isNotEmpty,
      builder: (context) {
        return ListView.builder(
          itemBuilder: (context, index) {
            return buildTaskItem(
              model: model[index],
              cubit: cubit,
              context: context,
              index: index,
              contextBloc: contextBloc,
              petModel: petModel,
            );
          },
          itemCount: model.length,
        );
      },
      fallback: (context) {
        if (model.isEmpty) {
          return const Center(
            child: Image(
              image: CachedNetworkImageProvider(
                'https://img.freepik.com/premium-photo/fun-illustration-cat-with-mask_183364-54530.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.1.798062041.1678310296&semt=ais',
              ),
            ),
          );
        } else {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
      });
}
