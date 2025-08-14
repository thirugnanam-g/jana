import 'package:dio/dio.dart';

class SupabaseService {
  final Dio _dio = Dio();

  final String baseUrl = "https://czdtledbihojglyzqybp.supabase.co";
  final String apiKey =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImN6ZHRsZWRiaWhvamdseXpxeWJwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTAyNDA4MzQsImV4cCI6MjA2NTgxNjgzNH0.dns3IrHHxmvGy7cBtdyCqmYM8XjPYt3ab4EYeVxeBDs";

  final String tableName = "staff_attendance";

  Future<List<dynamic>> fetchData() async {
    try {
      final response = await _dio.get(
        "$baseUrl/rest/v1/$tableName",
        queryParameters: {
          "select": "*",
          "order": "created_at.desc",
        },
        options: Options(
          headers: {
            "apikey": apiKey,
            "Authorization": "Bearer $apiKey",
            "Content-Type": "application/json",
            "Prefer": "return=representation",
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      } else {
        throw Exception("Failed to fetch data: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching data: $e");
    }
  }
}