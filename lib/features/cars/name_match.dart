/// Flexible owner-name matching (SPEC §8, FR-09).
enum NameMatch { match, partial, noMatch }

/// Normalises a name before comparing:
/// removes tashkeel and tatweel, unifies أ/إ/آ/ٱ → ا, ة → ه, ى → ي,
/// drops the «ال» prefix, joins «عبد ال…» forms, lowercases Latin letters
/// and collapses spaces.
List<String> nameTokens(String input) {
  var s = input.trim().toLowerCase();
  s = s.replaceAll(RegExp('[ً-ْٰـ]'), '');
  s = s
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  final raw = s.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

  // «عبد الله» and «عبدالله» are the same name.
  final joined = <String>[];
  for (var i = 0; i < raw.length; i++) {
    if (raw[i] == 'عبد' && i + 1 < raw.length) {
      joined.add('عبد${raw[i + 1]}');
      i++;
    } else {
      joined.add(raw[i]);
    }
  }

  return joined.map((t) {
    if (t.startsWith('عبدال')) return 'عبد${t.substring(5)}';
    if (t.startsWith('ال') && t.length > 3) return t.substring(2);
    return t;
  }).toList();
}

/// match: same first name and same family (last) name.
/// partial: at least one name in common. noMatch: nothing in common.
NameMatch compareNames(String userName, String ownerName) {
  final a = nameTokens(userName);
  final b = nameTokens(ownerName);
  if (a.isEmpty || b.isEmpty) return NameMatch.noMatch;

  final sameFirst = a.first == b.first;
  final bothHaveFamily = a.length > 1 && b.length > 1;
  if (sameFirst && bothHaveFamily && a.last == b.last) return NameMatch.match;
  if (a.toSet().intersection(b.toSet()).isNotEmpty) return NameMatch.partial;
  return NameMatch.noMatch;
}
