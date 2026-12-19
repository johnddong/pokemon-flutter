class SeriesListItem {
  SeriesListItem({required this.id, required this.name, this.logo});

  final String id;
  final String name;
  final String? logo;

  factory SeriesListItem.fromJson(Map<String, dynamic> json) {
    return SeriesListItem(
      id: json['id'],
      name: json['name'],
      logo: json['logo'] as String?,
    );
  }
}
