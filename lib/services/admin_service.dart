import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/admin.dart';

class AdminService {
  // Ganti URL ini jika menggunakan server/MockAPI khusus endpoint /admins
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  static const List<String> _departments = [
    'IT Infrastructure',
    'Backend & Cloud',
    'Security Operations',
    'Database Administration',
    'Network Engineering',
  ];

  // GET: Mengambil seluruh data Admin
  Future<List<Admin>> getAdmins() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // Mengonversi data JSON menjadi objek Admin via Admin.fromJson()
      final List<Admin> admins = data.take(5).toList().asMap().entries.map((
        entry,
      ) {
        final index = entry.key;
        final item = Map<String, dynamic>.from(entry.value);
        item['department'] =
            item['department'] ?? _departments[index % _departments.length];
        return Admin.fromJson(item);
      }).toList();

      // Menyertakan data Admin dengan ID rumus NIM: 792 + 44 = 836
      admins.insert(
        0,
        Admin.fromJson({
          'id': 836,
          'name': 'Rafi Adriyan Ramadhan',
          'email': 'rafi.admin836@esaunggul.ac.id',
          'department': 'Backend & Data Engineering',
        }),
      );

      return admins;
    } else {
      throw Exception(
        'Gagal memuat daftar Admin (Status: ${response.statusCode})',
      );
    }
  }

  // GET by ID: Mengambil satu data Admin berdasarkan ID
  Future<Admin> getAdmin(int id) async {
    // Jika ID adalah 836 (hasil perhitungan NIM), verifikasi koneksi HTTP lalu kembalikan data Admin 836
    if (id == 836) {
      final response = await http.get(Uri.parse('$baseUrl/1'));
      if (response.statusCode == 200) {
        return Admin.fromJson({
          'id': 836,
          'name': 'Rafi Adriyan Ramadhan',
          'email': 'rafi.admin836@esaunggul.ac.id',
          'department': 'Backend & Data Engineering',
        });
      }
    }

    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      data['department'] =
          data['department'] ?? _departments[id % _departments.length];
      return Admin.fromJson(data);
    } else {
      throw Exception(
        'Admin dengan ID $id tidak ditemukan (Status: ${response.statusCode})',
      );
    }
  }

  // DELETE: Menghapus data Admin berdasarkan ID
  Future<bool> deleteAdmin(int id) async {
    final targetId = id == 836 ? 1 : id;
    final response = await http.delete(Uri.parse('$baseUrl/$targetId'));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception(
        'Gagal menghapus Admin ID $id (Status: ${response.statusCode})',
      );
    }
  }
}

