import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiResult {
  const ApiResult({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;
}

class DashboardMenu {
  const DashboardMenu({
    required this.title,
    required this.description,
    required this.iconName,
  });

  final String title;
  final String description;
  final String iconName;

  factory DashboardMenu.fromJson(Map<String, dynamic> json) {
    return DashboardMenu(
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconName: json['icon_name']?.toString() ?? 'inventory',
    );
  }
}

class ApiService {
  static const String baseUrl = 'http://localhost:8080';

  static Future<ApiResult> register({
    required String email,
    required String namaCabang,
    required String password,
    required String konfirmasiPassword,
  }) {
    return _post('/api/register', {
      'email': email,
      'nama_cabang': namaCabang,
      'password': password,
      'konfirmasi_password': konfirmasiPassword,
    });
  }

  static Future<ApiResult> login({
    required String namaCabang,
    required String password,
  }) {
    return _post('/api/login', {
      'nama_cabang': namaCabang,
      'password': password,
    });
  }

  static Future<ApiResult> forgotPassword({required String email}) {
    return _post('/api/forgot-password', {'email': email});
  }

  static Future<ApiResult> resetPassword({
    required String token,
    required String password,
    required String konfirmasiPassword,
  }) {
    return _post('/api/reset-password', {
      'token': token,
      'password': password,
      'konfirmasi_password': konfirmasiPassword,
    });
  }

  static Future<List<DashboardMenu>> getDashboardMenus() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/dashboard-menus'));
      final jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
      final items = jsonBody['data'];

      if (response.statusCode == 200 && items is List) {
        return items
            .whereType<Map<String, dynamic>>()
            .map(DashboardMenu.fromJson)
            .toList();
      }
    } catch (_) {
      // Kalau backend belum jalan, dashboard tetap memakai menu bawaan.
    }

    return const [
      DashboardMenu(
        title: 'Produk',
        description: 'Laman ini berisi jenis, ukuran, dan harga produk',
        iconName: 'inventory',
      ),
      DashboardMenu(
        title: 'Pelaporan',
        description: 'Laman ini berisi data produk yang ada di pusat dan cabang',
        iconName: 'assignment',
      ),
      DashboardMenu(
        title: 'Cabang',
        description: 'Laman ini berisi tentang informasi semua cabang',
        iconName: 'store',
      ),
    ];
  }

  static Future<ApiResult> _post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final success = decoded['success'] == true;
      final message = decoded['message']?.toString() ?? 'Tidak ada pesan.';
      final data = decoded['data'] is Map<String, dynamic>
          ? decoded['data'] as Map<String, dynamic>
          : null;

      return ApiResult(success: success, message: message, data: data);
    } catch (_) {
      return const ApiResult(
        success: false,
        message: 'Tidak bisa terhubung ke server. Pastikan CI4 sudah berjalan.',
      );
    }
  }
}
