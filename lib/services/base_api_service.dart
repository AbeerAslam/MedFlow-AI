import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

abstract class BaseApiService<T> {
  final String baseUrl;
  final T Function(Map<String, dynamic>) fromJson;

  BaseApiService({required this.baseUrl, required this.fromJson});

  Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<T>> getAll() async {
    final headers = await getHeaders();
    final res = await http.get(Uri.parse('$baseUrl/'), headers: headers);

    print('GET $baseUrl/');
    print('Status: ${res.statusCode}');
    print('Response: ${res.body}');

    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((item) => fromJson(item)).toList();
    } else {
      throw Exception('Failed to fetch data: ${res.statusCode} — ${res.body}');
    }
  }


  Future<T> getById(String id) async {
    final headers = await getHeaders();
    final res = await http.get(Uri.parse('$baseUrl/$id'), headers: headers);

    if (res.statusCode == 200) {
      return fromJson(json.decode(res.body));
    } else {
      throw Exception('Item not found');
    }
  }

  Future<T> create(Map<String, dynamic> body) async {
    final headers = await getHeaders();
    final res = await http.post(
      Uri.parse('$baseUrl/'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return fromJson(json.decode(res.body));
    } else {
      throw Exception('Failed to create item');
    }
  }

  Future<T> update(String id, Map<String, dynamic> body) async {
    final headers = await getHeaders();
    final res = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      return fromJson(json.decode(res.body));
    } else {
      throw Exception('Failed to update item');
    }
  }

  Future<void> delete(String id) async {
    final headers = await getHeaders();
    final res = await http.delete(Uri.parse('$baseUrl/$id'), headers: headers);

    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Failed to delete item');
    }
  }
}
