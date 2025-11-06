import 'package:squeak/features/availability/domain/entities/Appointments/get_Appointments_entities.dart';

import '../../../data/model/availabilities/client_vet_model.dart';
import '../../../domain/entities/Appointments/update_appointments_entities.dart';

abstract class AppointmentsState {}

class AppointmentsInitial extends AppointmentsState {}

///todo Create Appointments
class CreateAppointmentsLoading extends AppointmentsState {}

class CreateAppointmentsToVetICareSuccess extends AppointmentsState {}

class CreateExistedClientAppointment extends AppointmentsState {}

class CreateNewPetAppointment extends AppointmentsState {}
class NavigateToRateScreen extends AppointmentsState {}

class CreateNewPetAndClientAppointment extends AppointmentsState {}

class CreateAppointmentsSuccess extends AppointmentsState {
  CreateAppointmentsEntities createAppointmentsEntities;

  CreateAppointmentsSuccess(this.createAppointmentsEntities);
}

class CreateAppointmentsError extends AppointmentsState {
  DataClient? dataClient;

  CreateAppointmentsError(this.dataClient);
}

///todo Update Appointments
class UpdateAppointmentsLoading extends AppointmentsState {}

class UpdateAppointmentsSuccess extends AppointmentsState {}

class UpdateAppointmentsError extends AppointmentsState {}

///todo Delete Appointments
class DeleteAppointmentsLoading extends AppointmentsState {}

class DeleteAppointmentsSuccess extends AppointmentsState {}

class DeleteAppointmentsError extends AppointmentsState {}

///todo Get Appointments
class GetAppointmentsLoading extends AppointmentsState {}

class GetAppointmentsSuccess extends AppointmentsState {}
class GetAppointmentsSuccessAndEmpty extends AppointmentsState {}

class GetAppointmentsError extends AppointmentsState {}

///todo Delete Availabilities
class GetClientTOClinicLoading extends AppointmentsState {}

class GetClientTOClinicSuccess extends AppointmentsState {
  DataClient dataClient;

  GetClientTOClinicSuccess(this.dataClient);
}

class GetClientTOClinicError extends AppointmentsState {
  DataClient dataClient;

  GetClientTOClinicError(this.dataClient);
}
