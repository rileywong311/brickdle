class LegoSet {
  final String number;
  final String theme;
  final String subtheme;
  final String name;
  final int pieces;
  final double price;
  final int year;

  /// Where the "See in Store" button goes: the CSV's `Store link` column when
  /// it has one, otherwise a LEGO.com search (see [resolveStoreUrl]).
  final String storeUrl;
  late String imageUrl;

  bool get hasSubtheme => subtheme != '';

  LegoSet(
      {required this.number,
      required this.theme,
      required this.subtheme,
      required this.name,
      required this.pieces,
      required this.price,
      required this.year,
      String? storeUrl})
      : storeUrl = resolveStoreUrl(number: number, name: name, link: storeUrl) {
    // imageUrl = 'https://images.brickset.com/sets/images/$number.jpg';
    // url above broken with signiture
    //     ══╡ EXCEPTION CAUGHT BY IMAGE RESOURCE SERVICE ╞════════════════════════════════════════════════════
    //    The following Event object was thrown resolving an image frame:
    //       [object Event]
    //
    //    When the exception was thrown, this was the stack
    //
    //    Image provider: NetworkImage("https://images.brickset.com/sets/images/xxxx.jpg", scale: 1.0)
    //    Image key: NetworkImage("https://images.brickset.com/sets/images/xxxx.jpg", scale: 1.0)
    // ════════════════════════════════════════════════════════════════════════════════════════════════════
    imageUrl = 'https://img.bricklink.com/ItemImage/SL/$number.png';
  }

  factory LegoSet.fromList(List<dynamic> list) {
    return LegoSet(
        number: list[0].toString(),
        theme: list[1].toString(),
        subtheme: list[2].toString(),
        name: list[3].toString(),
        pieces: double.parse(list[4]) as int,
        price: double.parse(list[5]),
        year: int.parse(list[6]),
        storeUrl: storeLinkFromList(list));
  }

  /// The 8th field (`Store link`), or null for older 7-field rows.
  static String? storeLinkFromList(List<dynamic> list) =>
      list.length > 7 ? list[7].toString() : null;
}

/// The store link to use: [link] when it is an https link, otherwise a
/// LEGO.com search on the retail number (the part before the dash) when that is
/// numeric, or on the set name when it is not (e.g. SAMSONITE-4).
String resolveStoreUrl(
    {required String number, required String name, String? link}) {
  final trimmed = link?.trim() ?? '';
  if (trimmed.startsWith('https://')) return trimmed;

  const base = 'https://www.lego.com/en-us/search?q=';
  final retail = number.split('-').first;
  if (RegExp(r'^\d+$').hasMatch(retail)) return '$base$retail';
  return '$base${Uri.encodeQueryComponent(name)}';
}
