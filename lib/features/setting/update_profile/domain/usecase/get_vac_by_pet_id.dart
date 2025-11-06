import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/usecase/base_usecase.dart';
import '../entities/vac_pet_entities.dart';
import '../entities/vaccination_entities.dart';
import '../repository/base_update_profile_repository.dart';

class GetAllVacPetUseCase extends BaseUseCase<PetVacEntities, GetVacByPetIdParameters> {
  final BaseUpdateProfileRepository baseUpdateProfileRepository;

  GetAllVacPetUseCase(this.baseUpdateProfileRepository);

  @override
  Future<Either<Failure, PetVacEntities>> call(GetVacByPetIdParameters parameters) async {
    return await baseUpdateProfileRepository.getVacPet(parameters);
  }
}
