import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/tugas.dart';

class ApiService {

  // Alamat backend
  static const String baseUrl = 'http://localhost:3000/api/tugas';

  // 1. Mengambil data tugas
  static Future<List<Tugas>> getTugas() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((item) => Tugas.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data tugas');
    }
  }

  // 2. Menambahkan tugas
  static Future<void> tambahTugas(
    String judul,
    String deskripsi,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'judul': judul,
        'deskripsi': deskripsi,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Gagal menambahkan tugas');
    }
  }

  // 3. Mengubah tugas
  static Future<void> ubahTugas(
    int id,
    String judul,
    String deskripsi,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'judul': judul,
        'deskripsi': deskripsi,
        'status': status,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengubah tugas');
    }
  }

  // 4. Menghapus tugas
  static Future<void> hapusTugas(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus tugas');
    }
  }
}
