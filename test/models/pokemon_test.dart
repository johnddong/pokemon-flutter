import 'package:flutter_test/flutter_test.dart';
import 'package:pokemon/models/pokemon.dart';

Pokemon buildPokemon({
  required String name,
  String? formName,
  bool isDefault = true,
}) {
  return Pokemon(
    id: 1,
    name: name,
    speciesId: 1,
    speciesName: name,
    isDefault: isDefault,
    formName: formName,
    imageUrl: null,
    types: const ['normal'],
    weight: 1,
    height: 1,
    abilities: const [],
    stats: const [],
  );
}

void main() {
  group('Title,', () {
    group('no badge,', () {
      test('keeps the plain name and shows no badge text', () {
        final pokemon = buildPokemon(name: 'meowth');

        expect(pokemon.formName, isNull);
        expect(pokemon.displayName, 'Meowth');
        expect(pokemon.formNameDisplayName, '');
      });

      test('turns hyphens in a default name into spaces', () {
        final pokemon = buildPokemon(name: 'mr-mime');

        expect(pokemon.displayName, 'Mr Mime');
        expect(pokemon.formNameDisplayName, '');
      });
    });

    group('badge with a short name,', () {
      test('regional form trims the form from the title', () {
        final pokemon = buildPokemon(
          name: 'meowth-galar',
          formName: 'galar',
          isDefault: false,
        );

        expect(pokemon.displayName, 'Meowth');
        expect(pokemon.formNameDisplayName, 'Galar');
      });

      test('mega form with a variant shows "Mega Y" and trims the title', () {
        final pokemon = buildPokemon(
          name: 'charizard-mega-y',
          formName: 'mega-y',
          isDefault: false,
        );

        expect(pokemon.displayName, 'Charizard');
        expect(pokemon.formNameDisplayName, 'Mega Y');
      });
    });

    group('badge with a long name,', () {
      test('keeps every word of a multi-word name before the form', () {
        final pokemon = buildPokemon(
          name: 'urshifu-single-strike-gmax',
          formName: 'gmax',
          isDefault: false,
        );

        expect(pokemon.displayName, 'Urshifu Single Strike');
        expect(pokemon.formNameDisplayName, 'Gmax');
      });

      test('keeps both words of a hyphenated name before the form', () {
        final pokemon = buildPokemon(
          name: 'toxtricity-low-key-gmax',
          formName: 'gmax',
          isDefault: false,
        );

        expect(pokemon.displayName, 'Toxtricity Low Key');
        expect(pokemon.formNameDisplayName, 'Gmax');
      });
    });

    test('does not trim the title when the name does not end with the form', () {
      final pokemon = buildPokemon(
        name: 'meowth-galar',
        formName: 'alola',
        isDefault: false,
      );

      expect(pokemon.displayName, 'Meowth Galar');
      expect(pokemon.formNameDisplayName, 'Alola');
    });
  });
}
