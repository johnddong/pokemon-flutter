import 'package:pokemon/models/series.dart';

class Ability {
  Ability({required this.type, this.name, this.effect});
  final String type;
  final String? name;
  final String? effect;

  factory Ability.fromJson(Map<String, dynamic> json) {
    return Ability(
      type: json['type'] as String,
      name: json['name'] as String?,
      effect: json['effect'] as String?,
    );
  }
}

class Attack {
  Attack({this.cost, this.name, this.effect, this.damage});

  final List<String>? cost;
  final String? name;
  final String? effect;
  final String? damage;

  factory Attack.fromJson(Map<String, dynamic> json) {
    return Attack(
      cost: (json['cost'] as List?)?.map((c) => c as String).toList(),
      name: json['name'] as String?,
      effect: json['effect'] as String?,
      damage: json['damage']?.toString(), // return either int or string
    );
  }
}

class Weakness {
  Weakness({required this.type, this.value});

  final String type;
  final String? value;

  factory Weakness.fromJson(Map<String, dynamic> json) {
    return Weakness(
      type: json['type'] as String,
      value: json['value'] as String?,
    );
  }
}

class Resistance {
  Resistance({required this.type, this.value});

  final String type;
  final String? value;

  factory Resistance.fromJson(Map<String, dynamic> json) {
    return Resistance(
      type: json['type'] as String,
      value: json['value'] as String?,
    );
  }
}

class Legal {
  Legal({required this.standard, required this.expanded});

  final bool standard;
  final bool expanded;

  factory Legal.fromJson(Map<String, dynamic> json) {
    return Legal(
      standard: json['standard'] as bool,
      expanded: json['expanded'] as bool,
    );
  }
}

class Card {
  Card({
    required this.category,
    required this.id,
    this.illustrator,
    this.image,
    required this.localId,
    required this.name,
    required this.rarity,
    required this.set,
    this.dexId,
    this.hp,
    this.types,
    this.evolveFrom,
    this.description,
    this.stage,
    this.suffix,
    this.abilities,
    this.attacks,
    this.weaknesses,
    this.resistances,
    this.retreat,
    this.regulationMark,
    required this.legal,
    required this.updated,
  });

  final String category;
  final String id;
  final String? illustrator;
  final String? image;
  final String localId;
  final String name;
  final String rarity;
  final Set set;
  final List<int>? dexId;
  final int? hp;
  final List<String>? types;
  final String? evolveFrom;
  final String? description;
  final String? stage;
  final String? suffix;
  final List<Ability>? abilities;
  final List<Attack>? attacks;
  final List<Weakness>? weaknesses;
  final List<Resistance>? resistances;
  final int? retreat;
  final String? regulationMark;
  final Legal legal;
  final String updated;

  String? get imageUrl =>
      image == null || image!.isEmpty ? null : '$image/low.webp';

  // Filter out abilities that don't have a name or effect
  List<Ability> get validAbilities => (abilities ?? [])
      .where((ability) => ability.name != null && ability.effect != null)
      .toList();

  factory Card.fromJson(Map<String, dynamic> json) {
    return Card(
      category: json['category'] as String,
      id: json['id'] as String,
      illustrator: json['illustrator'] as String?,
      image: json['image'] as String?,
      localId: json['localId'] as String,
      name: json['name'] as String,
      rarity: json['rarity'] as String,
      set: Set.fromJson(json['set'] as Map<String, dynamic>),
      dexId: (json['dexId'] as List?)?.map((id) => id as int).toList(),
      hp: json['hp'] as int?,
      types: (json['types'] as List?)?.map((type) => type as String).toList(),
      evolveFrom: json['evolveFrom'] as String?,
      description: json['description'] as String?,
      stage: json['stage'] as String?,
      suffix: json['suffix'] as String?,
      abilities: (json['abilities'] as List?)
          ?.map((ability) => Ability.fromJson(ability as Map<String, dynamic>))
          .toList(),
      attacks: (json['attacks'] as List?)
          ?.map((attack) => Attack.fromJson(attack as Map<String, dynamic>))
          .toList(),
      weaknesses: (json['weaknesses'] as List?)
          ?.map(
            (weakness) => Weakness.fromJson(weakness as Map<String, dynamic>),
          )
          .toList(),
      resistances: (json['resistances'] as List?)
          ?.map(
            (resistance) =>
                Resistance.fromJson(resistance as Map<String, dynamic>),
          )
          .toList(),
      retreat: json['retreat'] as int?,
      regulationMark: json['regulationMark'] as String?,
      legal: Legal.fromJson(json['legal'] as Map<String, dynamic>),
      updated: json['updated'] as String,
    );
  }
}
