import 'package:flutter_test/flutter_test.dart';
import 'package:pokemon/models/ability_info.dart';

void main() {
  group('AbilityInfo', () {
    test('displayAbility capitalizes each hyphen-separated word', () {
      final ability = AbilityInfo(isHidden: false, name: 'sand-veil');

      expect(ability.displayAbility, 'Sand Veil');
    });

    test('fromJson reads name and hidden flag from the API shape', () {
      final ability = AbilityInfo.fromJson({
        'is_hidden': true,
        'ability': {'name': 'drizzle'},
      });
      expect(ability.name, 'drizzle');
      expect(ability.isHidden, isTrue);
    });
  });
}
