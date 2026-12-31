import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pokemon/models/card.dart';
import 'package:pokemon/models/series.dart';
import 'package:pokemon/models/series_list_item.dart';

// Series → Set → Card

class TcgdexApi {
  static const String host = 'api.tcgdex.net';

  // Get all series
  static Future<List<SeriesListItem>> getAllSeries() async {
    final response = await http.get(Uri.https(host, '/v2/en/series'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load series: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body);

    final List<SeriesListItem> allSeries = data
        .map((s) => SeriesListItem.fromJson(s as Map<String, dynamic>))
        .toList()
        .reversed // reverse to show latest series first
        .toList();

    return allSeries;
  }

  // Get series by id
  static Future<Series> getSeriesById(String seriesId) async {
    final response = await http.get(Uri.https(host, '/v2/en/series/$seriesId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load series: ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    return Series.fromJson(data);
  }

  // Get set by id
  static Future<Set> getSetById(String setId) async {
    final response = await http.get(Uri.https(host, '/v2/en/sets/$setId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load cards: ${response.statusCode}');
    }
    final Map<String, dynamic> data = jsonDecode(response.body);

    return Set.fromJson(data);
  }

  // Get card by id
  static Future<Card> getCardById(String cardId) async {
    final response = await http.get(Uri.https(host, '/v2/en/cards/$cardId'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load card: ${response.statusCode}');
    }
    final Map<String, dynamic> data = jsonDecode(response.body);

    return Card.fromJson(data);
  }
}
