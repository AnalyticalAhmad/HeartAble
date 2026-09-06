import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'proposal_provider.dart';
import '../services/profile_service.dart';
import '../models/profile_model.dart';

// 1. Profile Service Provider
final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(ref.watch(apiClientProvider));
});

// 2. Profile Details State Class
class ProfileState {
  final ProfileModel? profile;
  final DisabilityInfoModel? disability;
  final PartnerPreferencesModel? preferences;
  final PrivacySettingsModel? privacy;
  final bool isLoading;
  final String? error;

  ProfileState({
    this.profile,
    this.disability,
    this.preferences,
    this.privacy,
    this.isLoading = false,
    this.error,
  });

  ProfileState copyWith({
    ProfileModel? profile,
    DisabilityInfoModel? disability,
    PartnerPreferencesModel? preferences,
    PrivacySettingsModel? privacy,
    bool? isLoading,
    String? error,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      disability: disability ?? this.disability,
      preferences: preferences ?? this.preferences,
      privacy: privacy ?? this.privacy,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CurrentProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileService _profileService;

  CurrentProfileNotifier(this._profileService) : super(ProfileState()) {
    loadCurrentProfile();
  }

  // Load profile from backend
  Future<void> loadCurrentProfile() async {
    state = state.copyWith(isLoading: true);
    try {
      final data = await _profileService.fetchMyProfile();
      state = ProfileState(
        profile: data['profile'] != null
            ? ProfileModel.fromJson(data['profile'])
            : null,
        disability: data['disability'] != null
            ? DisabilityInfoModel.fromJson(data['disability'])
            : null,
        preferences: data['preferences'] != null
            ? PartnerPreferencesModel.fromJson(data['preferences'])
            : null,
        privacy: data['privacy'] != null
            ? PrivacySettingsModel.fromJson(data['privacy'])
            : null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  // Load profile components manually
  void setInitialState({
    ProfileModel? profile,
    DisabilityInfoModel? disability,
    PartnerPreferencesModel? preferences,
    PrivacySettingsModel? privacy,
  }) {
    state = ProfileState(
      profile: profile,
      disability: disability,
      preferences: preferences,
      privacy: privacy,
    );
  }

  // Setup demographic details
  Future<bool> setupProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      final profile = await _profileService.setupProfile(data);
      state = state.copyWith(profile: profile, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Update Name
  Future<bool> updateName(String fullName) async {
    state = state.copyWith(isLoading: true);
    try {
      final updatedName = await _profileService.updateName(fullName);
      if (state.profile != null) {
        state = state.copyWith(
          profile: state.profile!.copyWith(fullName: updatedName),
          isLoading: false,
        );
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Setup disability info
  Future<bool> setupDisability({
    required List<String> categories,
    required String description,
    required bool wheelchair,
    required bool independentLiving,
    String? notes,
    String? categoryDetails,
    String? otherSupportDetails,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final disability = await _profileService.setupDisability(
        categories: categories,
        description: description,
        wheelchair: wheelchair,
        independentLiving: independentLiving,
        notes: notes,
        categoryDetails: categoryDetails,
        otherSupportDetails: otherSupportDetails,
      );
      state = state.copyWith(disability: disability, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Setup partner preferences
  Future<bool> setupPreferences({
    required int minAge,
    required int maxAge,
    required String country,
    required String city,
    required String religion,
    required String maritalStatus,
    required List<String> preferredDisabilities,
    required String education,
    required String qualities,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final preferences = await _profileService.setupPreferences(
        minAge: minAge,
        maxAge: maxAge,
        country: country,
        city: city,
        religion: religion,
        maritalStatus: maritalStatus,
        preferredDisabilities: preferredDisabilities,
        education: education,
        qualities: qualities,
      );
      state = state.copyWith(preferences: preferences, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Setup privacy settings
  Future<bool> setupPrivacy({
    required bool showEmail,
    required bool showPhone,
    required bool hideContactDetails,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final privacy = await _profileService.setupPrivacy(
        showEmail: showEmail,
        showPhone: showPhone,
        hideContactDetails: hideContactDetails,
      );
      state = state.copyWith(privacy: privacy, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  // Photo upload
  Future<bool> uploadPhoto(List<int> imageBytes, String fileName) async {
    state = state.copyWith(isLoading: true);
    try {
      final url =
          await _profileService.uploadProfilePhoto(imageBytes, fileName);
      if (state.profile != null) {
        state = state.copyWith(
          profile: state.profile!.copyWith(profilePicture: url),
          isLoading: false,
        );
      } else {
        // Fallback placeholder profile
        state = state.copyWith(
          profile: ProfileModel(
            id: '',
            userId: '',
            profilePicture: url,
            dateOfBirth: '',
            gender: 'Other',
            city: '',
            country: '',
            religion: '',
            sect: '',
            maritalStatus: 'Single',
            education: '',
            profession: '',
            occupation: '',
            height: '',
            languagesSpoken: [],
            aboutMe: '',
            myStory: '',
          ),
          isLoading: false,
        );
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }
}

final currentProfileProvider =
    StateNotifierProvider<CurrentProfileNotifier, ProfileState>((ref) {
  return CurrentProfileNotifier(ref.watch(profileServiceProvider));
});

// Extension to update ProfileModel fields easily
extension ProfileModelExtension on ProfileModel {
  ProfileModel copyWith({
    String? fullName,
    String? profilePicture,
    String? dateOfBirth,
    String? gender,
    String? city,
    String? country,
    String? religion,
    String? sect,
    String? maritalStatus,
    String? education,
    String? profession,
    String? occupation,
    String? height,
    List<String>? languagesSpoken,
    String? aboutMe,
    String? myStory,
  }) {
    return ProfileModel(
      id: id,
      userId: userId,
      fullName: fullName ?? this.fullName,
      profilePicture: profilePicture ?? this.profilePicture,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      country: country ?? this.country,
      religion: religion ?? this.religion,
      sect: sect ?? this.sect,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      education: education ?? this.education,
      profession: profession ?? this.profession,
      occupation: occupation ?? this.occupation,
      height: height ?? this.height,
      languagesSpoken: languagesSpoken ?? this.languagesSpoken,
      aboutMe: aboutMe ?? this.aboutMe,
      myStory: myStory ?? this.myStory,
    );
  }
}

// 5. Suggested Matches Notifier (For Home/Feed)
class SuggestedMatchesNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final ProfileService _profileService;
  final Ref _ref;

  SuggestedMatchesNotifier(this._profileService, this._ref)
      : super(const AsyncValue.loading()) {
    loadSuggestions();
  }

  Future<void> loadSuggestions() async {
    state = const AsyncValue.loading();
    try {
      final suggestions = await _profileService.getSuggestedMatches();
      state = AsyncValue.data(suggestions);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void markUnmatched(String targetUserId) {
    final currentList = state.value;
    if (currentList == null) return;

    state = AsyncValue.data(
      currentList.map((item) {
        final profile = item['profile'] as ProfileModel;
        if (profile.userId != targetUserId) return item;
        return {
          ...item,
          'isMatched': false,
          'isLiked': false,
          'hasLikedMe': false,
          'requestToMeId': null,
          'isProposed': false,
          'hasProposedToMe': false,
          'proposalToMeId': null,
        };
      }).toList(),
    );
  }

  // Like action
  Future<void> likeProfile(String targetUserId) async {
    final currentList = state.value;
    if (currentList == null) return;

    try {
      await _profileService.expressInterest(targetUserId);

      // Notify proposal provider to refresh inbox state
      _ref.read(proposalInboxProvider.notifier).fetchInbox();

      // Update local state without full reload
      final updatedList = currentList.map((item) {
        final profile = item['profile'] as ProfileModel;
        if (profile.userId == targetUserId) {
          return {...item, 'isLiked': true};
        }
        return item;
      }).toList();
      state = AsyncValue.data(updatedList);
    } catch (_) {}
  }

  // Cancel interest action
  Future<void> cancelInterest(String targetUserId) async {
    final currentList = state.value;
    if (currentList == null) return;

    try {
      await _profileService.cancelInterest(targetUserId);

      // Notify proposal provider to refresh inbox state
      _ref.read(proposalInboxProvider.notifier).fetchInbox();

      // Update local state without full reload
      final updatedList = currentList.map((item) {
        final profile = item['profile'] as ProfileModel;
        if (profile.userId == targetUserId) {
          return {...item, 'isLiked': false};
        }
        return item;
      }).toList();
      state = AsyncValue.data(updatedList);
    } catch (_) {}
  }

  Future<bool> unfriend(String targetUserId) async {
    final currentList = state.value;
    if (currentList == null) return false;

    try {
      await _profileService.unfriend(targetUserId);

      markUnmatched(targetUserId);

      await _ref.read(proposalInboxProvider.notifier).fetchInbox();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final suggestedMatchesProvider = StateNotifierProvider<SuggestedMatchesNotifier,
    AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return SuggestedMatchesNotifier(ref.watch(profileServiceProvider), ref);
});
