import 'dart:convert';

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String preferredLanguage;
  final bool saveHistory;
  
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.preferredLanguage,
    required this.saveHistory,
  });
  
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      preferredLanguage: map['preferredLanguage'] ?? 'en',
      saveHistory: map['saveHistory'] ?? true,
    );
  }
  
  factory UserModel.fromJson(String source) => UserModel.fromMap(json.decode(source));
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'preferredLanguage': preferredLanguage,
      'saveHistory': saveHistory,
    };
  }
  
  String toJson() => json.encode(toMap());
  
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? preferredLanguage,
    bool? saveHistory,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      saveHistory: saveHistory ?? this.saveHistory,
    );
  }
}

