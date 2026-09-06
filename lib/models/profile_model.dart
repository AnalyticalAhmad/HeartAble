class ProfileModel {
  final String id;
  final String userId;
  final String fullName;
  final String profilePicture;
  final String dateOfBirth;
  final String gender;
  final String city;
  final String country;
  final String religion;
  final String sect;
  final String maritalStatus;
  final String education;
  final String profession;
  final String occupation;
  final String height;
  final List<String> languagesSpoken;
  final String aboutMe;
  final String myStory;
  final String familyValues;
  final String interests;
  final String foodPreference;
  final String smoking;
  final String religiousPreference;
  final List<String> personalityTags;
  final bool isVerified;

  int get age {
    if (dateOfBirth.isEmpty) return 25;
    try {
      if (dateOfBirth.contains('/')) {
        final parts = dateOfBirth.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          final dob = DateTime(year, month, day);
          final now = DateTime.now();
          int calculatedAge = now.year - dob.year;
          if (now.month < dob.month ||
              (now.month == dob.month && now.day < dob.day)) {
            calculatedAge--;
          }
          return calculatedAge;
        }
      }
      final date = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      int calculatedAge = now.year - date.year;
      if (now.month < date.month ||
          (now.month == date.month && now.day < date.day)) {
        calculatedAge--;
      }
      return calculatedAge;
    } catch (e) {
      return 25; // Default fallback
    }
  }

  ProfileModel({
    required this.id,
    required this.userId,
    this.fullName = '',
    required this.profilePicture,
    required this.dateOfBirth,
    required this.gender,
    required this.city,
    required this.country,
    required this.religion,
    required this.sect,
    required this.maritalStatus,
    required this.education,
    required this.profession,
    required this.occupation,
    required this.height,
    required this.languagesSpoken,
    required this.aboutMe,
    required this.myStory,
    this.familyValues = '',
    this.interests = '',
    this.foodPreference = '',
    this.smoking = '',
    this.religiousPreference = '',
    this.personalityTags = const [],
    this.isVerified = false,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] is Map
          ? (json['userId']['_id'] ?? '')
          : (json['userId'] ?? ''),
      fullName: json['userId'] is Map
          ? (json['userId']['fullName'] ?? 'User')
          : 'User',
      profilePicture: json['profilePicture'] ?? '',
      dateOfBirth: json['dateOfBirth'] ?? '',
      gender: json['gender'] ?? 'Other',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      religion: json['religion'] ?? '',
      sect: json['sect'] ?? '',
      maritalStatus: json['maritalStatus'] ?? 'Single',
      education: json['education'] ?? '',
      profession: json['profession'] ?? '',
      occupation: json['occupation'] ?? '',
      height: json['height'] ?? '',
      languagesSpoken: (json['languagesSpoken'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      aboutMe: json['aboutMe'] ?? '',
      myStory: json['myStory'] ?? '',
      familyValues: json['familyValues'] ?? '',
      interests: json['interests'] ?? '',
      foodPreference: json['foodPreference'] ?? '',
      smoking: json['smoking'] ?? '',
      religiousPreference: json['religiousPreference'] ?? '',
      personalityTags: (json['personalityTags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'fullName': fullName,
      'profilePicture': profilePicture,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'city': city,
      'country': country,
      'religion': religion,
      'sect': sect,
      'maritalStatus': maritalStatus,
      'education': education,
      'profession': profession,
      'occupation': occupation,
      'height': height,
      'languagesSpoken': languagesSpoken,
      'aboutMe': aboutMe,
      'myStory': myStory,
      'familyValues': familyValues,
      'interests': interests,
      'foodPreference': foodPreference,
      'smoking': smoking,
      'religiousPreference': religiousPreference,
      'personalityTags': personalityTags,
      'isVerified': isVerified,
    };
  }
}

class DisabilityInfoModel {
  final String id;
  final String userId;
  final List<String> disabilityCategory;
  final String disabilityDescription;
  final bool wheelchairUser;
  final bool independentLiving;
  final String additionalNotes;
  final String categoryDetails;
  final String otherSupportDetails;

  DisabilityInfoModel({
    required this.id,
    required this.userId,
    required this.disabilityCategory,
    required this.disabilityDescription,
    required this.wheelchairUser,
    required this.independentLiving,
    required this.additionalNotes,
    required this.categoryDetails,
    required this.otherSupportDetails,
  });

  factory DisabilityInfoModel.fromJson(Map<String, dynamic> json) {
    return DisabilityInfoModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      disabilityCategory: (json['disabilityCategory'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      disabilityDescription: json['disabilityDescription'] ?? '',
      wheelchairUser: json['wheelchairUser'] ?? false,
      independentLiving: json['independentLiving'] ?? false,
      additionalNotes: json['additionalNotes'] ?? '',
      categoryDetails: json['categoryDetails'] ?? '',
      otherSupportDetails: json['otherSupportDetails'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'disabilityCategory': disabilityCategory,
      'disabilityDescription': disabilityDescription,
      'wheelchairUser': wheelchairUser,
      'independentLiving': independentLiving,
      'additionalNotes': additionalNotes,
      'categoryDetails': categoryDetails,
      'otherSupportDetails': otherSupportDetails,
    };
  }
}

class PartnerPreferencesModel {
  final String id;
  final String userId;
  final int minAge;
  final int maxAge;
  final String preferredCountry;
  final String preferredCity;
  final String religionPreference;
  final String maritalStatusPreference;
  final List<String> disabilityPreference;
  final String educationPreference;
  final String importantQualities;

  PartnerPreferencesModel({
    required this.id,
    required this.userId,
    required this.minAge,
    required this.maxAge,
    required this.preferredCountry,
    required this.preferredCity,
    required this.religionPreference,
    required this.maritalStatusPreference,
    required this.disabilityPreference,
    required this.educationPreference,
    required this.importantQualities,
  });

  factory PartnerPreferencesModel.fromJson(Map<String, dynamic> json) {
    final ageRange = json['preferredAgeRange'] ?? {};
    return PartnerPreferencesModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      minAge: ageRange['min'] ?? 18,
      maxAge: ageRange['max'] ?? 70,
      preferredCountry: json['preferredCountry'] ?? 'Any',
      preferredCity: json['preferredCity'] ?? 'Any',
      religionPreference: json['religionPreference'] ?? 'Any',
      maritalStatusPreference: json['maritalStatusPreference'] ?? 'Any',
      disabilityPreference: (json['disabilityPreference'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      educationPreference: json['educationPreference'] ?? 'Any',
      importantQualities: json['importantQualities'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'preferredAgeRange': {'min': minAge, 'max': maxAge},
      'preferredCountry': preferredCountry,
      'preferredCity': preferredCity,
      'religionPreference': religionPreference,
      'maritalStatusPreference': maritalStatusPreference,
      'disabilityPreference': disabilityPreference,
      'educationPreference': educationPreference,
      'importantQualities': importantQualities,
    };
  }
}

class PrivacySettingsModel {
  final String id;
  final String userId;
  final bool showEmail;
  final bool showMobileNumber;
  final bool hideContactDetails;

  PrivacySettingsModel({
    required this.id,
    required this.userId,
    required this.showEmail,
    required this.showMobileNumber,
    required this.hideContactDetails,
  });

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) {
    return PrivacySettingsModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      showEmail: json['showEmail'] ?? false,
      showMobileNumber: json['showMobileNumber'] ?? false,
      hideContactDetails: json['hideContactDetails'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'showEmail': showEmail,
      'showMobileNumber': showMobileNumber,
      'hideContactDetails': hideContactDetails,
    };
  }
}
