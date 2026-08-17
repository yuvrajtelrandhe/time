/// Represents the signed-in account, including the onboarding survey
/// fields collected at registration (name, age, sex, purpose of use).
class AppUser {
  final String email;
  String name;
  int? age;
  String? sex; // 'Male' | 'Female' | 'Non-binary' | 'Prefer not to say'
  String? purpose; // why they're using TimeFlow

  AppUser({
    required this.email,
    required this.name,
    this.age,
    this.sex,
    this.purpose,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'age': age,
        'sex': sex,
        'purpose': purpose,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        email: json['email'] as String,
        name: json['name'] as String? ?? '',
        age: json['age'] as int?,
        sex: json['sex'] as String?,
        purpose: json['purpose'] as String?,
      );
}
