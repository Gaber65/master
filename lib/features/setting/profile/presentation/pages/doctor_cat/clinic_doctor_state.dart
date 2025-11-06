part of 'clinic_doctor_cubit.dart';

abstract class ClinicDoctorState {}

class ClinicDoctorInitial extends ClinicDoctorState {}

class ClinicDoctorLoading extends ClinicDoctorState {}

class ClinicDoctorSuccess extends ClinicDoctorState {
  final ClinicDoctorModel model;

  ClinicDoctorSuccess(this.model);
}

class ClinicDoctorError extends ClinicDoctorState {}
