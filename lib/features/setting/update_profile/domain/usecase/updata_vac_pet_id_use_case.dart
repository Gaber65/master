import 'package:dartz/dartz.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/usecase/base_usecase.dart';
import '../entities/add_peets_data.dart';
import '../repository/base_update_profile_repository.dart';
import 'add_vac_pet_use_case.dart';

class UpdateVacPetIdUseCase extends BaseUseCase<AddNewPetData, PostVacPetsParameters> {
  final BaseUpdateProfileRepository baseProfileRepository;

  UpdateVacPetIdUseCase(this.baseProfileRepository);

  @override
  Future<Either<Failure, AddNewPetData>> call(
      PostVacPetsParameters parameters) async {
    return await baseProfileRepository.updatePetsVev(parameters);
  }
}
