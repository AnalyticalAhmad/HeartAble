import 'package:dio/dio.dart';
import '../core/network/token_store.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import '../models/profile_model.dart';
import '../models/user_model.dart';

class ProfileService {
  final ApiClient _apiClient;

  ProfileService(this._apiClient);

  // Setup Basic & Demographic Details (Step 1 & 5)
  Future<ProfileModel> setupProfile(Map<String, dynamic> data) async {
    try {
      final response =
          await _apiClient.post(ApiEndpoints.setupProfile, data: data);
      return ProfileModel.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Setup Disability details (Step 4)
  Future<DisabilityInfoModel> setupDisability({
    required List<String> categories,
    required String description,
    required bool wheelchair,
    required bool independentLiving,
    String? notes,
    String? categoryDetails,
    String? otherSupportDetails,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.setupDisability,
        data: {
          'disabilityCategory': categories,
          'disabilityDescription': description,
          'wheelchairUser': wheelchair,
          'independentLiving': independentLiving,
          'additionalNotes': notes ?? '',
          'categoryDetails': categoryDetails ?? '',
          'otherSupportDetails': otherSupportDetails ?? '',
        },
      );
      return DisabilityInfoModel.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Setup Partner preferences (Step 6)
  Future<PartnerPreferencesModel> setupPreferences({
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
    try {
      final response = await _apiClient.post(
        ApiEndpoints.setupPreferences,
        data: {
          'preferredAgeRange': {'min': minAge, 'max': maxAge},
          'preferredCountry': country,
          'preferredCity': city,
          'religionPreference': religion,
          'maritalStatusPreference': maritalStatus,
          'disabilityPreference': preferredDisabilities,
          'educationPreference': education,
          'importantQualities': qualities,
        },
      );
      return PartnerPreferencesModel.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Setup Privacy settings (Step 7)
  Future<PrivacySettingsModel> setupPrivacy({
    required bool showEmail,
    required bool showPhone,
    required bool hideContactDetails,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.setupPrivacy,
        data: {
          'showEmail': showEmail,
          'showMobileNumber': showPhone,
          'hideContactDetails': hideContactDetails,
        },
      );
      return PrivacySettingsModel.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Upload Photo (Step 3 / Onboarding image picker save)
  Future<String> uploadProfilePhoto(
      List<int> imageBytes, String fileName) async {
    try {
      final actualFileName = fileName.isNotEmpty ? fileName : 'upload.jpg';
      final hasExtension = actualFileName.contains('.');
      final finalFileName =
          hasExtension ? actualFileName : '$actualFileName.jpg';

      final formData = FormData.fromMap({
        'photo': MultipartFile.fromBytes(
          imageBytes,
          filename: finalFileName,
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });

      // Use TokenStore as the definitive token source
      final token = TokenStore.token;
      print(
          '=== UPLOAD: TokenStore.token=${token != null ? "FOUND" : "MISSING"} ===');

      final response = await _apiClient.dio.post(
        ApiEndpoints.uploadPhoto,
        data: formData,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );

      return response.data['data']['profilePicture'];
    } catch (e) {
      print('UPLOAD ERROR: $e');
      rethrow;
    }
  }

  // Update Name
  Future<String> updateName(String fullName) async {
    try {
      final response = await _apiClient.put(
        ApiEndpoints.updateName,
        data: {'fullName': fullName},
      );
      return response.data['data']['fullName'];
    } catch (e) {
      rethrow;
    }
  }

  // Fetch My Profile
  Future<Map<String, dynamic>> fetchMyProfile() async {
    try {
      // /auth/me returns the user, profile, disability, preferences, privacy
      final response = await _apiClient.get(ApiEndpoints.me);
      return response.data['data'];
    } catch (e) {
      rethrow;
    }
  }

  // Get suggested feed profiles
  Future<List<Map<String, dynamic>>> getSuggestedMatches() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.suggested);
      final List listData = response.data['data'];

      return listData.map<Map<String, dynamic>>((item) {
        return {
          'profile': ProfileModel.fromJson(item['profile']),
          'disability': item['disability'] != null
              ? DisabilityInfoModel.fromJson(item['disability'])
              : null,
          'privacy': item['privacy'] != null
              ? PrivacySettingsModel.fromJson(item['privacy'])
              : null,
          'matchPercentage': item['matchPercentage'] ?? 70,
          'compatibility': item['compatibility'] ?? const [],
          'isLiked': item['isLiked'] ?? false,
          'hasLikedMe': item['hasLikedMe'] ?? false,
          'requestToMeId': item['requestToMeId'],
          'isProposed': item['isProposed'] ?? false,
          'hasProposedToMe': item['hasProposedToMe'] ?? false,
          'proposalToMeId': item['proposalToMeId'],
          'isMatched': item['isMatched'] ?? false,
          'conversationId': item['conversationId'],
        };
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Get detailed profile elements for click views
  Future<Map<String, dynamic>> getProfileById(String userId) async {
    try {
      final response = await _apiClient.get(ApiEndpoints.userProfile(userId));
      final data = response.data['data'];

      return {
        'user': UserModel.fromJson(data['user']),
        'profile': data['profile'] != null
            ? ProfileModel.fromJson(data['profile'])
            : null,
        'disability': data['disability'] != null
            ? DisabilityInfoModel.fromJson(data['disability'])
            : null,
        'preferences': data['preferences'] != null
            ? PartnerPreferencesModel.fromJson(data['preferences'])
            : null,
        'privacy': data['privacy'] != null
            ? PrivacySettingsModel.fromJson(data['privacy'])
            : null,
        'isLiked': data['isLiked'] ?? false,
        'hasLikedMe': data['hasLikedMe'] ?? false,
        'requestToMeId': data['requestToMeId'],
        'isProposed': data['isProposed'] ?? false,
        'hasProposedToMe': data['hasProposedToMe'] ?? false,
        'proposalToMeId': data['proposalToMeId'],
        'isMatched': data['isMatched'] ?? false,
        'conversationId': data['conversationId'],
      };
    } catch (e) {
      rethrow;
    }
  }

  // Bookmark / Send Interest
  Future<void> expressInterest(String receiverId) async {
    try {
      await _apiClient.post(
        ApiEndpoints.interest,
        data: {'receiverId': receiverId},
      );
    } catch (e) {
      rethrow;
    }
  }

  // Cancel / Withdraw Interest
  Future<void> cancelInterest(String receiverId) async {
    try {
      await _apiClient.delete(ApiEndpoints.cancelInterest(receiverId));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unfriend(String userId) async {
    await _apiClient.delete(ApiEndpoints.unfriend(userId));
  }
}
