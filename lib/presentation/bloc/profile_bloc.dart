import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_budget/domain/entities/wallet_profile.dart';
import 'package:personal_budget/domain/repositories/transaction_repository.dart';
import 'package:personal_budget/domain/entities/transaction.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;

  ProfileBloc(this.profileRepository) : super(ProfileInitial()) {
    on<LoadProfiles>(_onLoadProfiles);
    on<CreateProfile>(_onCreateProfile);
    on<SwitchProfile>(_onSwitchProfile);
  }

  Future<void> _onLoadProfiles(LoadProfiles event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final profiles = await profileRepository.getProfiles();
      final active = await profileRepository.getActiveProfile();
      emit(ProfilesLoaded(profiles: profiles, activeProfile: active));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onCreateProfile(CreateProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final newProfile = WalletProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: event.name,
        type: event.type,
        createdAt: DateTime.now(),
        isActive: true,
      );
      final created = await profileRepository.createProfile(newProfile);
      await profileRepository.setActiveProfile(created.id);
      final profiles = await profileRepository.getProfiles();
      emit(ProfilesLoaded(profiles: profiles, activeProfile: created));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onSwitchProfile(SwitchProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      await profileRepository.setActiveProfile(event.profileId);
      final profiles = await profileRepository.getProfiles();
      final active = await profileRepository.getActiveProfile();
      emit(ProfilesLoaded(profiles: profiles, activeProfile: active));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadProfiles extends ProfileEvent {}
class CreateProfile extends ProfileEvent {
  final String name;
  final ProfileType type;
  const CreateProfile({required this.name, required this.type});
  @override
  List<Object?> get props => [name, type];
}
class SwitchProfile extends ProfileEvent {
  final String profileId;
  const SwitchProfile({required this.profileId});
  @override
  List<Object?> get props => [profileId];
}

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
class ProfilesLoaded extends ProfileState {
  final List<WalletProfile> profiles;
  final WalletProfile? activeProfile;

  const ProfilesLoaded({required this.profiles, this.activeProfile});

  WalletProfile get active => activeProfile ?? profiles.first;

  @override
  List<Object?> get props => [profiles, activeProfile];
}
