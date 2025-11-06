import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/add_peets_data.dart';
import '../../../../../../core/network/end-points.dart';
import '../../../../../../core/usecase/base_usecase.dart';
import '../../../../../setting/update_profile/data/model/get_pet_vac_model.dart';
import '../../../../../setting/update_profile/domain/entities/vac_pet_entities.dart';
import '../../../../../setting/update_profile/domain/entities/vaccination_entities.dart';
import '../../../../../setting/update_profile/domain/repository/base_update_profile_repository.dart';
import '../../../../../setting/update_profile/domain/usecase/add_vac_pet_use_case.dart';
import '../../../../../setting/update_profile/domain/usecase/get_all_vac_use_case.dart';
import '../../../../../setting/update_profile/domain/usecase/get_vac_by_pet_id.dart';
import '../../../../../setting/update_profile/domain/usecase/updata_vac_pet_id_use_case.dart';

part 'vaccination_state.dart';

class VaccinationCubit extends Cubit<VaccinationState> {
  VaccinationCubit(
    this.getAllVacUseCase,
    this.postVacPetsUseCase,
    this.getAllVacPetUseCase,
    this.updateVacPetIdUseCase,
  ) : super(VaccinationInitial());

  static VaccinationCubit get(context) => BlocProvider.of(context);
  bool isButtonSheetShown = false;

  void changeBottomSheetShow({
    required bool isShow,
  }) {
    isButtonSheetShown = !isShow;
    emit(AppChangeBottomSheetState());
  }

  UpdateVacPetIdUseCase updateVacPetIdUseCase;

  Future<void> updateDate({
    required String comments,
    required String petId,
    required String data,
    required String vaccinationTypeId,
    required String vaccinationName,
    required String id,
    required bool statues,
    required int index,
    required context,
  }) async {
    emit(UpdateVacPetsLoadingState());

    final result = await updateVacPetIdUseCase(
      PostVacPetsParameters(
        petId: petId,
        vacDate: data,
        vaccinationTypeId: vaccinationTypeId,
        comment: comments,
        statues: statues,
        vaccinationId: id,
      ),
    );
    result.fold(
      (l) {
        emit(UpdateVacPetsErrorState());
      },
      (r) {
        emit(UpdateVacPetsSuccessState());
        print(r);
        if (r.success == true) {
          getVacPet(petId: petId);
          Navigator.pop(context);
        }
      },
    );
  }

  Future<void> deleteDate({
    required dynamic id,
  }) async {
    emit(DeleteVacPetsLoadingState());
    try {
      Response object = await DioFinalHelper.deleteData(
        method: '$version$petVacEndPoint/$id',
        token: CacheHelper.getData('refreshToken'),
      );
      print(object.data);
      petVacEntities?.data.removeWhere(
        (element) {
          return element.vaccinationId == id;
        },
      );

      emit(DeleteVacPetsSuccessState());
    } on DioException catch (error) {
      print(error.response!.data);
      emit(DeleteVacPetsErrorState(error.response!.data['message']));
    }
  }

  VacEntities? vacEntities;
  GetAllVacUseCase getAllVacUseCase;

  Future<void> getVaccinationName() async {
    emit(GetVaccinationLoadingState());
    final result = await getAllVacUseCase(const NoParameters());
    result.fold(
      (l) {
        emit(GetVaccinationErrorState(l.message));
      },
      (r) {
        vacEntities = r;
        print(r);
        emit(GetVaccinationSuccessState(r));
      },
    );
  }

  PostVacPetsUseCase postVacPetsUseCase;

  Future<void> createVac({
    required String petId,
    required int gender,
    required String data,
    required String comments,
    required String typeId,
    required String pitName,
    required bool statues,
  }) async {
    print(data);
    emit(AddVaccinationLoadingState());

    final result = await postVacPetsUseCase(
      PostVacPetsParameters(
        petId: petId,
        vacDate: data,
        vaccinationTypeId: '',
        comment: comments,
        statues: statues,
        vaccinationId: typeId,
      ),
    );

    result.fold((l) {
      emit(AddVaccinationErrorState(l.message));
    }, (r) {
      VaccinationModel vaccination = VaccinationModel(
        vaccinationName: valueVacItem,
        id: valueIdItem,
      );
      PetVacDataModel model = PetVacDataModel(
        vaccinationId: typeId,
        status: false,
        comment: comments,
        vacDate: data,
        petId: petId,
        vaccination: vaccination,
      );

      petVacEntities?.data.add(model);
      petVacEntities?.data.sort((a, b) => a.vacDate.compareTo(b.vacDate));

      emit(AddVaccinationSuccessState(r));
      getVacPet(petId: petId);
    });
  }

  GetAllVacPetUseCase getAllVacPetUseCase;
  PetVacEntities? petVacEntities;

  Future<void> getVacPet({
    required String petId,
  }) async {
    emit(GetVaccinationLoadingState());
    print(petId);
    final result = await getAllVacPetUseCase(
      GetVacByPetIdParameters(
        petId: petId,
      ),
    );
    result.fold(
      (l) {
        emit(GetVaccinationErrorState(l.message));
      },
      (r) {
        petVacEntities = r;
        print('************$r');
        petVacEntities?.data.sort((a, b) => a.vacDate.compareTo(b.vacDate));

        emit(GetPetVaccinationSuccessState(r));
      },
    );
  }

  bool? value;

  void changeState() {
    value = !value!;
    print(value);
    emit(ChangeStateVacState());
  }

  String valueVacItem = 'Select Service';
  String valueIdItem = '';

  void changeSelect({required String vacName, required String vacId}) {
    valueVacItem = vacName;
    valueIdItem = vacId;
    print('************$vacName');
    emit(ChangeStateVacState());
  }

  DateTime currentDateItem = DateTime.now();
  String timeDateItem = '';
  bool isSelectedTime = false;
  bool isSelectedVac = false;

  Future<void> selectDate(
    BuildContext context,
  ) async {
    DateTime tomorrowDateItem = currentDateItem.add(const Duration(days: 1));

    final DateTime? pickedDate = await showDatePicker(


      context: context,
      initialDate: tomorrowDateItem!,
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
    );
    if (pickedDate != null && pickedDate != currentDateItem) {
      currentDateItem = pickedDate;
      timeDateItem =
          "${pickedDate.day} / ${pickedDate.month} / ${pickedDate.year}";
      print(timeDateItem);
      emit(ChangeStateVacState());
    }
  }

  void changeSelectedTime() {
    if (valueIdItem.isEmpty) {
      isSelectedVac = true;
    } else {
      isSelectedVac = false;
    }
    emit(ChangeStateVacState());
  }
}
