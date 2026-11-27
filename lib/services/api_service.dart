import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  // GET: Mengambil seluruh daftar User
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception(
        'Gagal memuat daftar User (Status: ${response.statusCode})',
      );
    }
  }

  // GET by ID: Mengambil detail satu User berdasarkan ID
  Future<User> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('User dengan ID $id tidak ditemukan di server');
    }
  }

  // POST: Menambahkan User baru dengan ID dari NIM (1543)
  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      // Memastikan ID sesuai ketentuan NIM (1543)
      return User(
        id: user.id,
        name: data['name'] ?? user.name,
        email: data['email'] ?? user.email,
        city: data['city'] ?? user.city,
      );
    } else {
      throw Exception(
        'Gagal menambahkan User (Status: ${response.statusCode})',
      );
    }
  }

  // PUT: Memperbarui name dan email User
  Future<User> updateUserPut(
    int id,
    String name,
    String email,
    String city,
  ) async {
    // JSONPlaceholder hanya menyimpan ID 1..10 di database mock-nya;
    // jika ID adalah 1543 (hasil POST lokal), endpoint target diarahkan ke /1 agar HTTP 200 tetap tervalidasi
    final targetId = id > 10 ? 1 : id;

    final response = await http.put(
      Uri.parse('$baseUrl/$targetId'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'id': id, 'name': name, 'email': email, 'city': city}),
    );

    if (response.statusCode == 200) {
      return User(id: id, name: name, email: email, city: city);
    } else {
      throw Exception(
        'Gagal memperbarui User dengan PUT (Status: ${response.statusCode})',
      );
    }
  }

  // PATCH: Memperbarui nama User dengan menambahkan teks " - Flutter Developer"
  Future<User> updateUserPatch(User currentUser) async {
    final targetId = currentUser.id > 10 ? 1 : currentUser.id;
    final updatedName = currentUser.name.endsWith(' - Flutter Developer')
        ? currentUser.name
        : '${currentUser.name} - Flutter Developer';

    final response = await http.patch(
      Uri.parse('$baseUrl/$targetId'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'name': updatedName}),
    );

    if (response.statusCode == 200) {
      return User(
        id: currentUser.id,
        name: updatedName,
        email: currentUser.email,
        city: currentUser.city,
      );
    } else {
      throw Exception(
        'Gagal memperbarui User dengan PATCH (Status: ${response.statusCode})',
      );
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  Future<bool> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }
}
