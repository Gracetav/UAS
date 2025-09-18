import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  Future<Map<String, dynamic>> getRates() async {
    try {
      final uri = Uri.parse('https://api.exchangerate-api.com/v4/latest/USD');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final rates = data['rates'];
        if (rates is Map<String, dynamic>) {
          return rates;
        } else {
          throw Exception('Format data kurs tidak valid');
        }
      } else {
        throw Exception('Gagal memuat data kurs (kode: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Gagal memuat data kurs: $e');
    }
  }
}



