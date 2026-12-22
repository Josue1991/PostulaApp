import '../../domain/entities/profile.dart';
import '../ports/profile_repository.dart';

class LoadProfile {
  const LoadProfile(this.repository);

  final ProfileRepository repository;

  Future<Profile?> call() => repository.getProfile();
}
