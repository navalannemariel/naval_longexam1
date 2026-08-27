// The user model — maps the fields returned by the /auth/login and /users
// endpoints, plus the session tokens we need to keep the user signed in.
class User {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final String image;

  // Tokens are only present right after a successful login response, but we
  // still keep them on the model so they can be persisted together.
  final String? accessToken;
  final String? refreshToken;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.image,
    this.accessToken,
    this.refreshToken,
  });

  // Convenience getter used all over the profile UI.
  String get fullName => '$firstName $lastName'.trim();

  // It parses raw JSON coming from the dummyjson API (or from what we
  // previously saved to SharedPreferences) into a User object.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      image: json['image'] ?? '',

      // Newer dummyjson responses use "accessToken", older ones used
      // "token" — support both so login never silently fails to store it.
      accessToken: json['accessToken'] ?? json['token'],
      refreshToken: json['refreshToken'],
    );
  }

  // It converts the User back into JSON so it can be cached locally.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'gender': gender,
      'image': image,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}