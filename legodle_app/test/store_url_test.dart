import 'package:flutter_test/flutter_test.dart';
import 'package:legodle_app/models/lego_set.dart';

LegoSet setWith(String number, String name, {String? link}) => LegoSet(
  number: number,
  theme: 'T',
  subtheme: '',
  name: name,
  pieces: 500,
  price: 10,
  year: 2020,
  storeUrl: link,
);

void main() {
  const lego = 'https://www.lego.com/en-us/search?q=';
  const amazon =
      'https://www.amazon.com/gp/search?ie=UTF8&index=toys-and-games'
      '&keywords=LEGO%2060274';

  group('storeUrl', () {
    test('uses the Store link column when it has one', () {
      expect(setWith('60274-1', 'X', link: amazon).storeUrl, amazon);
    });

    test('empty or blank column falls back to a LEGO.com search', () {
      expect(setWith('60274-1', 'X', link: '').storeUrl, '${lego}60274');
      expect(setWith('60274-1', 'X', link: '  ').storeUrl, '${lego}60274');
      expect(setWith('60274-1', 'X').storeUrl, '${lego}60274');
    });

    test('a column that is not an https link is ignored', () {
      expect(
        setWith('60274-1', 'X', link: 'javascript:alert(1)').storeUrl,
        '${lego}60274',
      );
    });

    test('numeric retail number searches on the number before the dash', () {
      expect(setWith('70222-1', 'Tormak').storeUrl, '${lego}70222');
      expect(setWith('5005-12', 'Y').storeUrl, '${lego}5005');
    });

    test('non-numeric retail number searches on the encoded set name', () {
      expect(
        setWith('SAMSONITE-4', "Blazer & Co's 100% (Set)").storeUrl,
        "${lego}Blazer+%26+Co%27s+100%25+%28Set%29",
      );
      expect(
        setWith('9781234567890-1', 'Book').storeUrl,
        '${lego}9781234567890',
      );
      expect(setWith('ISBN9781-1', 'Ideas Book').storeUrl, '${lego}Ideas+Book');
    });
  });

  group('storeLinkFromList', () {
    final seven = [
      '70222-1',
      'Chima',
      'Fire',
      'Blazer',
      '311.0',
      '29.99',
      '2015',
    ];

    test('7-field rows have no link', () {
      expect(LegoSet.storeLinkFromList(seven), isNull);
      expect(
        resolveStoreUrl(
          number: '70222-1',
          name: 'Blazer',
          link: LegoSet.storeLinkFromList(seven),
        ),
        '${lego}70222',
      );
    });

    test('8-field rows give the last field', () {
      expect(LegoSet.storeLinkFromList([...seven, amazon]), amazon);
    });

    test('an empty 8th field gives the LEGO.com fallback', () {
      final link = LegoSet.storeLinkFromList([...seven, '']);
      expect(
        resolveStoreUrl(number: '70222-1', name: 'Blazer', link: link),
        '${lego}70222',
      );
    });
  });
}
