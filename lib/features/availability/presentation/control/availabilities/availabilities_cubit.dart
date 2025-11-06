import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/network/dio.dart';

import '../../../../../core/main_basic/main_basic.dart';
import '../../../../../core/network/end-points.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../data/model/availabilities/client_vet_model.dart';
import '../../../domain/entities/availabilities/get_availabilities_entities.dart';
import '../../../domain/repository/base_availabilities_repository.dart';
import '../../../domain/use_case/availabilities/create_availabilities_use_case.dart';
import '../../../domain/use_case/availabilities/delete_availabilities_use_case.dart';
import '../../../domain/use_case/availabilities/get_availabilities_use_case.dart';
import '../../../domain/use_case/availabilities/update_availabilities_use_case.dart';
import 'availabilities_state.dart';

class AvailabilitiesCubit extends Cubit<AvailabilitiesState> {
  AvailabilitiesCubit(
    this.updateAvailabilitiesUseCase,
    this.createAvailabilitiesUseCase,
    this.deleteAvailabilitiesPostUseCase,
    this.getAvailabilitiesPostUseCase,
  ) : super(AvailabilitiesInitial());
  static AvailabilitiesCubit get(context) => BlocProvider.of(context);

  CreateAvailabilitiesUseCase createAvailabilitiesUseCase;
  Future<void> createAvailabilities({
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String note,
    required String clinicId,
    required String clinicCode,
  }) async {
    emit(CreateAvailabilitiesLoading());
    final result = await createAvailabilitiesUseCase(
      CreateAvailabilitiesParameters(
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        note: note,
        clinicCode: clinicCode,
        endTime: endTime,
        clinicId: clinicId,
      ),
    );
    result.fold(
      (l) => emit(CreateAvailabilitiesError()),
      (r) => emit(CreateAvailabilitiesSuccess(r)),
    );
  }

  UpdateAvailabilitiesUseCase updateAvailabilitiesUseCase;
  Future<void> updateAvailabilities({
    required String availabilitiesId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String note,
    required String clinicId,
    required String clinicCode,
  }) async {
    emit(UpdateAvailabilitiesLoading());
    final result = await updateAvailabilitiesUseCase(
      CreateAvailabilitiesParameters(
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        clinicId: clinicId,
        note: note,
        clinicCode: clinicCode,
        availabilitiesId: availabilitiesId,
      ),
    );
    result.fold(
      (l) => emit(UpdateAvailabilitiesError()),
      (r) => emit(UpdateAvailabilitiesSuccess()),
    );
  }

  DeleteAvailabilitiesUseCase deleteAvailabilitiesPostUseCase;
  Future<void> deleteAvailabilities({
    required String availabilitiesId,
  }) async {
    emit(DeleteAvailabilitiesLoading());
    final result = await deleteAvailabilitiesPostUseCase(
      GetAvailabilitiesParameters(
        clinicCode: availabilitiesId,
      ),
    );
    result.fold(
      (l) => emit(DeleteAvailabilitiesError()),
      (r) => emit(DeleteAvailabilitiesSuccess()),
    );
  }

  GetAvailabilitiesUseCase getAvailabilitiesPostUseCase;
  GetAvailabilitiesEntities? availabilitiesEntities;
  Future<void> getAvailabilities({
    required String clinicCode,
  }) async {
    print('=========-------->$clinicCode');
    emit(GetAvailabilitiesLoading());
    final result = await getAvailabilitiesPostUseCase(
      GetAvailabilitiesParameters(
        clinicCode: clinicCode,
      ),
    );
    result.fold((l) {
      emit(GetAvailabilitiesError());
    }, (r) {
      availabilitiesEntities = r;
      print('********************** R *********************************');
      print(r);
      print('***********************************************************');

      emit(GetAvailabilitiesSuccess(r));
    });
  }

}
