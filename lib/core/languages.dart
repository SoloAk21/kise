/// The app's languages, each named in itself.
const kLanguages = [
  ('en', 'English'),
  ('am', 'አማርኛ'),
  ('om', 'Afaan Oromoo'),
  ('ti', 'ትግርኛ'),
  ('so', 'Soomaali'),
];

String languageName(String code) => kLanguages.firstWhere((x) => x.$1 == code, orElse: () => kLanguages.first).$2;

/// A supported app language for [code], English otherwise.
String appLang(String code) => kLanguages.any((x) => x.$1 == code) ? code : 'en';
