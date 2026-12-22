class Profile {
  const Profile(this.data);

  final Map<String, dynamic> data;

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(json);

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(data);
}
