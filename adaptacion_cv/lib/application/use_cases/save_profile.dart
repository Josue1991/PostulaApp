import '../../domain/entities/profile.dart';
import '../ports/profile_repository.dart';

class SaveProfile {
  const SaveProfile(this.repository);

  final ProfileRepository repository;

  Future<void> call(Profile profile) => repository.saveProfile(profile);
}
