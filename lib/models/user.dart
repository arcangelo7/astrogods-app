import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final int id;
  final String? email;
  @JsonKey(name: 'preferred_language')
  final String preferredLanguage;
  @JsonKey(name: 'given_name')
  final String? givenName;
  @JsonKey(name: 'family_name')
  final String? familyName;
  @JsonKey(name: 'birth_datetime')
  final DateTime? birthDatetime;
  @JsonKey(name: 'birth_latitude')
  final double? birthLatitude;
  @JsonKey(name: 'birth_longitude')
  final double? birthLongitude;
  @JsonKey(name: 'birth_place')
  final String? birthPlace;
  @JsonKey(name: 'unknown_time')
  final bool? unknownTime;
  @JsonKey(name: 'birth_time_fold')
  final int? birthTimeFold;
  @JsonKey(name: 'night_mode')
  final bool nightMode;
  @JsonKey(name: 'has_birth_data')
  final bool? hasBirthData;
  @JsonKey(name: 'has_password')
  final bool hasPassword;
  final String? gender;
  // Users cached by earlier versions lack this field until the next refresh
  @JsonKey(name: 'openrouter_connected', defaultValue: false)
  final bool openrouterConnected;
  @JsonKey(name: 'openrouter_model')
  final String? openrouterModel;
  @JsonKey(name: 'created_on')
  final DateTime createdOn;

  const User({
    required this.id,
    this.email,
    required this.preferredLanguage,
    this.givenName,
    this.familyName,
    this.birthDatetime,
    this.birthLatitude,
    this.birthLongitude,
    this.birthPlace,
    this.unknownTime,
    this.birthTimeFold,
    this.nightMode = true,
    this.hasBirthData,
    required this.hasPassword,
    this.gender,
    required this.openrouterConnected,
    this.openrouterModel,
    required this.createdOn,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    int? id,
    String? email,
    String? preferredLanguage,
    String? givenName,
    String? familyName,
    DateTime? birthDatetime,
    double? birthLatitude,
    double? birthLongitude,
    String? birthPlace,
    bool? unknownTime,
    int? birthTimeFold,
    bool? nightMode,
    bool? hasBirthData,
    bool? hasPassword,
    String? gender,
    bool? openrouterConnected,
    String? openrouterModel,
    DateTime? createdOn,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      birthDatetime: birthDatetime ?? this.birthDatetime,
      birthLatitude: birthLatitude ?? this.birthLatitude,
      birthLongitude: birthLongitude ?? this.birthLongitude,
      birthPlace: birthPlace ?? this.birthPlace,
      unknownTime: unknownTime ?? this.unknownTime,
      birthTimeFold: birthTimeFold ?? this.birthTimeFold,
      nightMode: nightMode ?? this.nightMode,
      hasBirthData: hasBirthData ?? this.hasBirthData,
      hasPassword: hasPassword ?? this.hasPassword,
      gender: gender ?? this.gender,
      openrouterConnected: openrouterConnected ?? this.openrouterConnected,
      openrouterModel: openrouterModel ?? this.openrouterModel,
      createdOn: createdOn ?? this.createdOn,
    );
  }

  String get fullName {
    if (givenName != null && familyName != null) {
      return '$givenName $familyName';
    }
    return email ?? '';
  }
}
