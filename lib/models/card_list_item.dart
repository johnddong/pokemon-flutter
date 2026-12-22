class CardListItem {
  CardListItem({
    required this.id,
    required this.localId,
    required this.name,
    this.image,
  });

  final String id;
  final String localId;
  final String name;
  final String? image;

  String? get imageUrl =>
      image == null || image!.isEmpty ? null : '$image/low.webp';

  String? get previewImageUrl =>
      image == null || image!.isEmpty ? null : '$image/high.webp';

  String get formattedLocalId {
    final formatted = int.tryParse(localId);
    if (formatted == null) return localId;
    return formatted.toString();
  }

  factory CardListItem.fromJson(Map<String, dynamic> json) {
    return CardListItem(
      id: json['id'] as String,
      localId: json['localId'] as String,
      name: json['name'] as String,
      image: json['image'] as String?,
    );
  }
}
