import 'package:shared_preferences/shared_preferences.dart';
import '../core/http_client.dart';

class AuthService {
  final ApiClient _api = ApiClient();

  Future<void> login(String username, String password) async {
    final data = await _api.post('/auth/login', {
      'username': username,
      'password': password,
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['token']);
    await prefs.setString('user', username);
    await prefs.setString('role', data['user']['role']);
    await prefs.setString('full_name', data['user']['full_name'] ?? '');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
