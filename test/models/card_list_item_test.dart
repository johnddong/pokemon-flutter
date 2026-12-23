import 'package:flutter_test/flutter_test.dart';
import 'package:pokemon/models/card_list_item.dart';

void main() {
  test('builds grid and preview urls when image is present', () {
    final card = CardListItem(
      id: 'svp-101',
      localId: '101',
      name: 'Pikachu',
      image: 'https://assets.tcgdex.net/en/sv/svp/101',
    );

    expect(card.imageUrl, 'https://assets.tcgdex.net/en/sv/svp/101/low.webp');
    expect(
      card.previewImageUrl,
      'https://assets.tcgdex.net/en/sv/svp/101/high.webp',
    );
  });

  test('returns null urls when image is missing', () {
    final card = CardListItem(id: 'svp-102', localId: '102', name: 'Oddish');

    expect(card.imageUrl, isNull);
    expect(card.previewImageUrl, isNull);
  });

  test('returns null urls when image is empty', () {
    final card = CardListItem(
      id: 'svp-102',
      localId: '102',
      name: 'Oddish',
      image: '',
    );

    expect(card.imageUrl, isNull);
    expect(card.previewImageUrl, isNull);
  });
}
