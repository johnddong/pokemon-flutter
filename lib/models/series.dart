import 'package:intl/intl.dart';
import 'package:pokemon/models/card_list_item.dart';

class CardCount {
  CardCount({required this.official, required this.total});

  final int official;
  final int total;

  factory CardCount.fromJson(Map<String, dynamic> json) {
    return CardCount(
      official: json['official'] as int,
      total: json['total'] as int,
    );
  }
}

class Set {
  Set({
    required this.id,
    required this.name,
    required this.cardCount,
    this.logo,
    this.symbol,
    this.releaseDate,
    this.cards,
  });

  final String id;
  final String name;
  final CardCount cardCount;
  final String? logo;
  final String? symbol;
  final String? releaseDate; // filled by sets endpoint
  final List<CardListItem>? cards; // filled by sets endpoint

  String? get formattedReleaseDate {
    final raw = releaseDate;
    if (raw == null || raw.isEmpty) return null;

    final date = DateTime.tryParse(raw);
    if (date == null) return raw;
    return DateFormat.yMMMd().format(date);
  }

  factory Set.fromJson(Map<String, dynamic> json) {
    return Set(
      id: json['id'] as String,
      name: json['name'] as String,
      cardCount: CardCount.fromJson(json['cardCount'] as Map<String, dynamic>),
      logo: json['logo'] as String?,
      symbol: json['symbol'] as String?,
      releaseDate: json['releaseDate'] as String?,
      cards: (json['cards'] as List?)
          ?.map((card) => CardListItem.fromJson(card as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Series {
  Series({required this.id, required this.name, required this.sets});

  final String id;
  final String name;
  final List<Set> sets;

  factory Series.fromJson(Map<String, dynamic> json) {
    return Series(
      id: json['id'] as String,
      name: json['name'] as String,
      sets: (json['sets'] as List)
          .map((s) => Set.fromJson(s as Map<String, dynamic>))
          .toList()
          .reversed // reverse to show latest sets first
          .toList(),
    );
  }
}
