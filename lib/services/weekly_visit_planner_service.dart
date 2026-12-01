import 'dart:convert';

import '../models/weekly_visit_plan_item.dart';
import 'api_config.dart';

class WeeklyVisitPlannerService {
  const WeeklyVisitPlannerService();

  Future<List<WeeklyVisitPlanItem>> fetchWeek(DateTime date) async {
    final weekStart = _monday(date);
    final uri = Uri.parse(
      '${ApiConfig.v1BaseUrl}/weekly-visit-plans',
    ).replace(queryParameters: {'week_start': _dateString(weekStart)});
    final response = await ApiConfig.get(
      uri,
      headers: await ApiConfig.getAuthHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_errorMessage(response.body, response.statusCode));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw const FormatException('Format jadwal mingguan tidak valid.');
    }

    return (decoded['data'] as List).map((item) {
      if (item is! Map) {
        throw const FormatException('Data jadwal mingguan tidak valid.');
      }

      return WeeklyVisitPlanItem.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  static DateTime _monday(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _errorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }

        final message = decoded['message'];
        if (message != null && message.toString().isNotEmpty) {
          return message.toString();
        }
      }
    } on FormatException {
      return 'Gagal memuat jadwal (status $statusCode).';
    }

    return 'Gagal memuat jadwal (status $statusCode).';
  }
}
