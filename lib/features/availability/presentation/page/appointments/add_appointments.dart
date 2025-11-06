import 'dart:convert';

import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconly/iconly.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/resources/constants_manager.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/widgets/elevated_button.dart';
import 'package:squeak/core/widgets/toast_state.dart';
import 'package:squeak/features/availability/data/data_source/appointment/base_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/data/model/availabilities/client_vet_model.dart';
import 'package:squeak/features/availability/presentation/control/appointments/appointments_cubit.dart';
import 'package:squeak/features/availability/presentation/control/appointments/appointments_state.dart';
import 'package:squeak/features/layout/layout.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_state.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

import '../../../../../core/main_basic/cache_helper.dart';
import '../../../../../core/network/end-points.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/my_form_field.dart';
import '../../../../../generated/l10n.dart';
import '../../../../setting/profile/presentation/pages/doctor_cat/clinic_doctor_cubit.dart';
import '../../../../setting/profile/presentation/pages/doctor_cat/clinic_doctor_model.dart';
import '../../../../setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';
import '../../../data/model/availabilities/client_vet_model.dart';
import '../../../data/model/availabilities/client_vet_model.dart';

class AddAppointments extends StatefulWidget {
  const AddAppointments({
    Key? key,
    required this.doctorId,
    required this.availabilityId,
    required this.numOfDays,
    required this.clinicCode,
    required this.startTime,
  }) : super(key: key);

  final String doctorId;
  final int numOfDays;
  final String availabilityId;
  final String clinicCode;
  final String startTime;


  @override
  State<AddAppointments> createState() => _AddAppointmentsState();
}

class _AddAppointmentsState extends State<AddAppointments> {
  double value = 10;
  var appointmentController = TextEditingController();
  var dateController = TextEditingController();
  var visitComment = TextEditingController();
  var formKey = GlobalKey<FormState>();

  DataClient? dataVetICare;
  bool isValidTime = false;
  bool isValidDate = false;
  bool isValidPet = false;
  bool isTimeReservedBefore = false;
  bool flagForModifyMultiPress = true;

  Datum? findPet(dynamic data, String petName) {
    for (var element in data) {
      if (element.name == petName) {
        return element;
      }
    }
    return null;
  }

  dynamic? foundPet;
  ClinicDoctorModel? clinicDoctorModel;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<AppointmentsCubit>()
            ..getClientToClinic(clinicCode: widget.clinicCode).then((value) {
              dataVetICare = value;
              if (CacheHelper.getData("isPet") == true) {
                foundPet = findPet(value.data!, CacheHelper.getData('name'));

                if (foundPet != null) {
                  CacheHelper.saveData(key: 'activeId', value: foundPet!.id);
                  dropDownId = foundPet!.id;
                  setState(() {});
                  print("foundPet${foundPet!.toJson()}");
                } else {
                  dropDownId = 'no pet found';
                  print('no pet found');
                }
              }
            }),
        ),
        BlocProvider(
          create: (context) => sl<SqueakCubit>()
            ..getOwnerPits().then(
              (value) {
                if (value.data!.length == 1) {
                  dropDown = '$imageUrl${value.data!.first.imageName}';
                  dropDownId = value.data!.first.petId;
                  petGender = value.data!.first.gender;
                  petName = value.data!.first.petName;
                  setState(() {});
                }
              },
            ),
        ),
        BlocProvider(
          create: (context) => ClinicDoctorCubit()
            ..getClinicDoctors(widget.clinicCode).then((value) {
              clinicDoctorModel = value;
            }),
        ),
      ],
      child: BlocConsumer<AppointmentsCubit, AppointmentsState>(
        listener: (context, state) {
          if (state is CreateNewPetAndClientAppointment ||
              state is CreateNewPetAppointment ||
              state is CreateExistedClientAppointment) {
            showTopSnackBar(
              Overlay.of(context),
              const CustomSnackBar.success(
                message: "Created appointment successfully ",
              ),
            );
            AppointmentsCubit.get(context).getAppointments();
            SqueakCubit.get(context).changeBottomNav(2);
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(
              builder: (context) {
                return const LayoutScreen();
              },
            ), (route) => false);
          }
          if (state is CreateAppointmentsError) {
            showTopSnackBar(
              Overlay.of(context),
              CustomSnackBar.info(
                backgroundColor: Colors.amber.shade300,
                icon: const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 90,
                ),
                message: state.dataClient!.errors.values.first[0]!,
              ),
            );
          }
        },
        builder: (context, state) {
          var cubit = AppointmentsCubit.get(context);
          return Form(
            key: formKey,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 3,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state is CreateAppointmentsLoading)
                      const LinearProgressIndicator(),
                    if (CacheHelper.getData('isPet') == false || CacheHelper.getData('isPet') == null)
                      Row(
                        children: [
                          Text(S.of(context).chosePet),
                          const Spacer(),
                          BlocConsumer<SqueakCubit, SqueakState>(
                            listener: (context, state) {
                              // TODO: implement listener
                            },
                            builder: (context, state) {
                              var cubit = SqueakCubit.get(context);
                              return (cubit.ownerPetsEntities != null)
                                  ? Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: buildDropDown(
                                        petsData:
                                            cubit.ownerPetsEntities!.data!,
                                      ),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: FadeIn(
                                        duration:
                                            const Duration(milliseconds: 400),
                                        child: Shimmer.fromColors(
                                          baseColor: Colors.grey.shade700,
                                          highlightColor: Colors.grey.shade600,
                                          child: const CircleAvatar(),
                                        ),
                                      ),
                                    );
                            },
                          ),
                        ],
                      ),
                    const SizedBox(
                      height: 12,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('choose doctor'),
                        BlocConsumer<ClinicDoctorCubit, ClinicDoctorState>(
                          listener: (context, state) {
                            // TODO: implement listener
                          },
                          builder: (context, state) {
                            return (clinicDoctorModel != null)
                                ? Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: buildDropDownDoctor(
                                      doctorsData: clinicDoctorModel!.data!,
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: FadeIn(
                                      duration:
                                          const Duration(milliseconds: 400),
                                      child: Shimmer.fromColors(
                                        baseColor: Colors.grey.shade700,
                                        highlightColor: Colors.grey.shade600,
                                        child: const CircleAvatar(),
                                      ),
                                    ),
                                  );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    if (CacheHelper.getData('isPet') == false ||
                        CacheHelper.getData('isPet') == null)
                      if (isValidPet)
                        const Text(
                          'Pet is required',
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                    Card(
                      child: InkWell(
                        onTap: () {
                          String _formatTime(String timeString) {
                            // Split the time string into hours, minutes, and seconds
                            List<String> parts = timeString.split(':');
                            int hours = int.parse(parts[0]);
                            int minutes = int.parse(parts[1]);
                            int seconds = int.parse(parts[2]);

                            // Determine AM or PM
                            String period = hours >= 12 ? 'PM' : 'AM';

                            // Convert hours to 12-hour format if needed
                            if (hours > 12) {
                              hours -= 12;
                            }

                            print(
                                '$hours:${minutes.toString().padLeft(2, '0')} $period');
                            // Format the time with hour, minute, and period
                            return '$hours:${minutes.toString().padLeft(2, '0')}';
                          }

                          showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: int.parse(widget.startTime.split(':')[0]),
                              minute: int.parse(widget.startTime.split(':')[1]),
                            ),
                            useRootNavigator: true,
                          ).then((value) {
                            appointmentController.text =
                                '${value!.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}:00';

                            print(appointmentController.text);
                            print(appointmentController.text);
                            print(value.format(context));
                            print('mohammed');

                          });
                        },
                        child: MyFormField(
                          controller: appointmentController,
                          type: TextInputType.emailAddress,
                          enable: false,
                          label: S.of(context).time,
                          validator: null,
                          isUpperCase: false,
                          suffix: const Icon(Icons.watch_later_outlined),
                          fillColor: Colors.white,
                        ),
                      ),
                    ),



                    if (isValidTime)
                      const Text(
                        'Time is required',
                        style: TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    const SizedBox(
                      width: 10,
                    ),
                    Card(
                      child: InkWell(
                        onTap: () async {
                          DateTime selectedDate = DateTime.now();
                          print(widget.numOfDays);
                          bool _isFriday(DateTime day) {
                            final weekdayForNumOfDays = [
                              DateTime.monday,
                              DateTime.thursday,
                              DateTime.wednesday,
                              DateTime.thursday,
                              DateTime.friday,
                              DateTime.saturday,
                              DateTime.sunday,
                            ];

                            return day.weekday == weekdayForNumOfDays[widget.numOfDays];
                          }

                          DateTime _getInitialDate() {
                            // Get the current date
                            DateTime currentDate = DateTime.now();

                            // Adjust currentDate to satisfy selectableDayPredicate
                            while (!_isFriday(currentDate)) {
                              currentDate =
                                  currentDate.subtract(const Duration(days: 1));
                            }

                            return currentDate;
                          }

                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: _getInitialDate(),
                            // Get initial date ensuring it's Friday
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2101),
                            selectableDayPredicate: _isFriday, // Function to disable days
                          ).then((value) {
                            dateController.text =
                                value.toString().substring(0, 10);
                            print(   dateController.text );
                            //compare between new appointment and old appointments

                            final cachedData = CacheHelper.getData('${CacheHelper.getData('phone')} appointment');
                            if (cachedData != null) {
                              final List<dynamic> decodedList = json.decode(cachedData);
                              final List<CachingAppointmentDateAndTime> appointments = decodedList.map((e) => CachingAppointmentDateAndTime.fromJson(e)).toList();

                              /// TODO caching appointment times ====>
                              for(int i = 0 ;i<appointments.length;i++){
                                if(appointments[i].clinicCode == widget.clinicCode&&appointments[i].time==appointmentController.text&&appointments[i].date== dateController.text ){
                                  print('duplicated');

                                }
                              }



                            }
                          });
                          if (picked != null && picked != selectedDate) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: MyFormField(
                          controller: dateController,
                          type: TextInputType.emailAddress,
                          enable: false,
                          label: S.of(context).date,
                          validator: null,
                          isUpperCase: false,
                          suffix: const Icon(Icons.calendar_month),
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    if (isValidDate == true)
                      const Text(
                        'Date is required',
                        style: TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    const SizedBox(
                      height: 12,
                    ),
                    MyFormField(
                      controller: visitComment,
                      type: TextInputType.emailAddress,
                      label: S.of(context).addComment,
                      validator: (value) {
                        // if (value!.isEmpty) {
                        //   return 'Please add Visit Comment';
                        // }
                        return null;
                      },
                      isUpperCase: false,
                      suffix: const Icon(IconlyLight.message),
                      fillColor: Colors.white,
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    BlocConsumer<AppointmentsCubit, AppointmentsState>(
                      listener: (context, state) {
                        // TODO: implement listener
                      },
                      builder: (context, state) {
                        return MyElevatedButton(
                          onPressed: () {
                            //handle multiple press
                              if  (flagForModifyMultiPress){
                                flagForModifyMultiPress = false;


                              if (appointmentController.text.isEmpty) {
                                print(isValidTime);
                                setState(() {
                                  isValidTime = true;
                                });
                              } else {
                                setState(() {
                                  isValidTime = false;
                                });
                              }
                              if (dateController.text.isEmpty) {
                                print(isValidDate);
                                setState(() {
                                  isValidDate = true;
                                });
                              } else {
                                setState(() {
                                  isValidDate = false;
                                });
                              }
                              if (dropDownId == null) {
                                setState(() {
                                  isValidPet = true;
                                });
                              } else {
                                setState(() {
                                  isValidPet = false;
                                });
                              }
                              if (formKey.currentState!.validate()) {
                                if (dataVetICare!.success) {
                                  print('Clinic exists');
                                  foundPet = findPet(dataVetICare!.data, petName ?? CacheHelper.getData('name'));
                                  if (foundPet != null) {
                                    print('Clinic exists and pet exists');
                                    cubit.createAppointmentsToVetICare(
                                      petId: foundPet!.id,
                                      doctorId: doctorId,
                                      clinicCode: widget.clinicCode,
                                      appointmentTime: appointmentController.text,
                                      appointmentDate: dateController.text,
                                      petGender: petGender ?? CacheHelper.getData('gender'),
                                      petName: petName ?? CacheHelper.getData('name'),
                                      clientId: foundPet!.clientId,
                                      isExisted: true,
                                      notExistedOrPet: false,
                                      isExistedNoPet: false,
                                    );
                                  } else {
                                    print(
                                        'Clinic exists but pet does not exist');
                                    cubit.createAppointmentsToVetICare(
                                      petId: dropDownId ?? 'petId',
                                      doctorId: doctorId,
                                      clinicCode: widget.clinicCode,
                                      appointmentTime:
                                          appointmentController.text,
                                      appointmentDate: dateController.text,
                                      petGender: petGender ??
                                          CacheHelper.getData('gender'),
                                      petName: petName ??
                                          CacheHelper.getData('name'),
                                      clientId:
                                          dataVetICare!.data!.first.clientId,
                                      isExisted: false,
                                      notExistedOrPet: false,
                                      isExistedNoPet: true,
                                    );
                                  }
                                } else {
                                  print('Clinic does not exist');
                                  cubit.createAppointmentsToVetICare(
                                    petId: (CacheHelper.getData('isPet') == false)
                                            ? CacheHelper.getData('activeId')
                                            : dropDownId!,
                                    doctorId: doctorId,
                                    clinicCode: widget.clinicCode,
                                    appointmentTime: appointmentController.text,
                                    appointmentDate: dateController.text,
                                    petGender: petGender!,
                                    petName: petName!,
                                    clientId: 'clientId',
                                    isExisted: false,
                                    notExistedOrPet: true,
                                    isExistedNoPet: false,
                                  );
                                }
                              }
                            }
                          },
                          text: S.of(context).addAppointment,
                          colors: appColorBtn,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String? dropDownId;
  String? dropDown;
  String? petName;
  int? petGender;

  Widget buildDropDown({required List<PetsData> petsData}) {
    return DropdownButton<PetsData>(
      onChanged: (newValue) {
        setState(() {
          dropDown = '$imageUrl${newValue!.imageName}';
          dropDownId = newValue.petId;
          petName = newValue.petName;
          petName = newValue.petName;
          petGender = newValue.gender;
          print(dropDownId);
          print(dropDown);

          showToast(
            context: context,
            text: 'you are acting ${newValue.petName}',
            state: ToastState.success,
          );
        });
      },
      isExpanded: false,
      iconSize: 0.0,
      elevation: 0,
      icon: const SizedBox.shrink(),
      underline: const SizedBox(),
      hint: CircleAvatar(
          backgroundImage: CachedNetworkImageProvider(
        dropDown ??
            'https://img.freepik.com/free-vector/businessman-character-avatar-isolated_24877-60111.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.1.798062041.1678310296&semt=ais',
      )),
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      items: petsData.map((PetsData value) {
        return DropdownMenuItem<PetsData>(
          value: value,
          child: CircleAvatar(
            radius: 20,
            backgroundImage:
                CachedNetworkImageProvider('$imageUrl${value.imageName}'),
          ),
        );
      }).toList(),
    );
  }

  String? doctorImage;
  String? doctorId;
  String? doctorName;

  Widget buildDropDownDoctor({required List<ClinicDoctor> doctorsData}) {
    return DropdownButton<ClinicDoctor>(
      onChanged: (newValue) {
        setState(() {
          doctorImage = newValue!.imageName;
          doctorId = newValue.id;
          doctorName = newValue.fullName;
        });
        print(doctorId);
        print(doctorImage);
      },
      isExpanded: false,
      iconSize: 0.0,
      elevation: 0,
      menuMaxHeight: 400,
      icon: const SizedBox.shrink(),
      underline: const SizedBox(),
      hint: Text(doctorName ?? 'Select doctor'),
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      items: doctorsData.map((ClinicDoctor value) {
        return DropdownMenuItem<ClinicDoctor>(
          value: value,
          child: Text(value.fullName),
        );
      }).toList(),
    );
  }
}
