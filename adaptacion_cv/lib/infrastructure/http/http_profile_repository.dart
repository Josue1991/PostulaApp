import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../application/ports/profile_repository.dart';
import '../../core/config/app_config.dart';
import '../../domain/entities/profile.dart';

class HttpProfileRepository implements ProfileRepository {
  HttpProfileRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _profileUri() => Uri.parse('${AppConfig.apiBaseUrl}/api/v1/profile');

  @override
  Future<Profile?> getProfile() async {
    final response = await _client.get(_profileUri());
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    if (data == null) return null;
    return Profile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<void> saveProfile(Profile profile) async {
    final response = await _client.put(
      _profileUri(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(profile.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
  }
}
