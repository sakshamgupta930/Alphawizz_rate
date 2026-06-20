import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/rate_model.dart';

class StorageService {
  static const String _ratesKey = 'rates_data';

  Future<bool> saveRates(List<Rate> rates) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> rawData = rates
          .map((r) => r.toJson())
          .toList();
      final String jsonString = jsonEncode(rawData);
      return await prefs.setString(_ratesKey, jsonString);
    } catch (e) {
      return false;
    }
  }

  Future<List<Rate>> loadRates() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_ratesKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final List<dynamic> rawData = jsonDecode(jsonString) as List<dynamic>;
      return rawData
          .map((item) => Rate.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
