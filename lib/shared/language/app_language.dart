import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A language a fan can pick: its English name and its own name.
class AppLanguage {
  const AppLanguage(this.name, this.nativeName);

  final String name;
  final String nativeName;
}

/// English is the app's main language and the default choice.
const englishLanguage = AppLanguage('English', 'English');

/// The official and national languages of the world's countries,
/// A to Z by English name. English is kept separately, as the main one.
const worldLanguages = <AppLanguage>[
  AppLanguage('Afrikaans', 'Afrikaans'),
  AppLanguage('Albanian', 'Shqip'),
  AppLanguage('Amharic', 'አማርኛ'),
  AppLanguage('Arabic', 'العربية'),
  AppLanguage('Armenian', 'Հայերեն'),
  AppLanguage('Aymara', 'Aymar aru'),
  AppLanguage('Azerbaijani', 'Azərbaycan dili'),
  AppLanguage('Belarusian', 'Беларуская'),
  AppLanguage('Bengali', 'বাংলা'),
  AppLanguage('Bislama', 'Bislama'),
  AppLanguage('Bosnian', 'Bosanski'),
  AppLanguage('Bulgarian', 'Български'),
  AppLanguage('Burmese', 'မြန်မာ'),
  AppLanguage('Catalan', 'Català'),
  AppLanguage('Chichewa', 'Chichewa'),
  AppLanguage('Chinese', '中文'),
  AppLanguage('Comorian', 'Shikomori'),
  AppLanguage('Croatian', 'Hrvatski'),
  AppLanguage('Czech', 'Čeština'),
  AppLanguage('Danish', 'Dansk'),
  AppLanguage('Dari', 'دری'),
  AppLanguage('Dhivehi', 'ދިވެހި'),
  AppLanguage('Dutch', 'Nederlands'),
  AppLanguage('Dzongkha', 'རྫོང་ཁ'),
  AppLanguage('Estonian', 'Eesti'),
  AppLanguage('Fijian', 'Vosa Vakaviti'),
  AppLanguage('Filipino', 'Filipino'),
  AppLanguage('Finnish', 'Suomi'),
  AppLanguage('French', 'Français'),
  AppLanguage('Georgian', 'ქართული'),
  AppLanguage('German', 'Deutsch'),
  AppLanguage('Gilbertese', 'Taetae ni Kiribati'),
  AppLanguage('Greek', 'Ελληνικά'),
  AppLanguage('Guarani', 'Avañeʼẽ'),
  AppLanguage('Haitian Creole', 'Kreyòl ayisyen'),
  AppLanguage('Hebrew', 'עברית'),
  AppLanguage('Hindi', 'हिन्दी'),
  AppLanguage('Hiri Motu', 'Hiri Motu'),
  AppLanguage('Hungarian', 'Magyar'),
  AppLanguage('Icelandic', 'Íslenska'),
  AppLanguage('Indonesian', 'Bahasa Indonesia'),
  AppLanguage('Irish', 'Gaeilge'),
  AppLanguage('Italian', 'Italiano'),
  AppLanguage('Japanese', '日本語'),
  AppLanguage('Kazakh', 'Қазақ тілі'),
  AppLanguage('Khmer', 'ខ្មែរ'),
  AppLanguage('Kinyarwanda', 'Ikinyarwanda'),
  AppLanguage('Kirundi', 'Ikirundi'),
  AppLanguage('Korean', '한국어'),
  AppLanguage('Kurdish', 'Kurdî'),
  AppLanguage('Kyrgyz', 'Кыргызча'),
  AppLanguage('Lao', 'ລາວ'),
  AppLanguage('Latin', 'Latina'),
  AppLanguage('Latvian', 'Latviešu'),
  AppLanguage('Lithuanian', 'Lietuvių'),
  AppLanguage('Luxembourgish', 'Lëtzebuergesch'),
  AppLanguage('Macedonian', 'Македонски'),
  AppLanguage('Malagasy', 'Malagasy'),
  AppLanguage('Malay', 'Bahasa Melayu'),
  AppLanguage('Maltese', 'Malti'),
  AppLanguage('Māori', 'Te Reo Māori'),
  AppLanguage('Marshallese', 'Kajin M̧ajeļ'),
  AppLanguage('Mongolian', 'Монгол'),
  AppLanguage('Montenegrin', 'Crnogorski'),
  AppLanguage('Nauruan', 'Dorerin Naoero'),
  AppLanguage('Ndebele', 'isiNdebele'),
  AppLanguage('Nepali', 'नेपाली'),
  AppLanguage('Northern Sotho', 'Sepedi'),
  AppLanguage('Norwegian', 'Norsk'),
  AppLanguage('Palauan', 'Tekoi er a Belau'),
  AppLanguage('Pashto', 'پښتو'),
  AppLanguage('Persian', 'فارسی'),
  AppLanguage('Polish', 'Polski'),
  AppLanguage('Portuguese', 'Português'),
  AppLanguage('Quechua', 'Runa Simi'),
  AppLanguage('Romanian', 'Română'),
  AppLanguage('Romansh', 'Rumantsch'),
  AppLanguage('Russian', 'Русский'),
  AppLanguage('Samoan', 'Gagana Samoa'),
  AppLanguage('Sango', 'Sängö'),
  AppLanguage('Serbian', 'Српски'),
  AppLanguage('Sesotho', 'Sesotho'),
  AppLanguage('Setswana', 'Setswana'),
  AppLanguage('Seychellois Creole', 'Kreol seselwa'),
  AppLanguage('Shona', 'chiShona'),
  AppLanguage('Sinhala', 'සිංහල'),
  AppLanguage('Slovak', 'Slovenčina'),
  AppLanguage('Slovenian', 'Slovenščina'),
  AppLanguage('Somali', 'Soomaali'),
  AppLanguage('Spanish', 'Español'),
  AppLanguage('Swahili', 'Kiswahili'),
  AppLanguage('Swati', 'siSwati'),
  AppLanguage('Swedish', 'Svenska'),
  AppLanguage('Tajik', 'Тоҷикӣ'),
  AppLanguage('Tamil', 'தமிழ்'),
  AppLanguage('Tetum', 'Tetun'),
  AppLanguage('Thai', 'ไทย'),
  AppLanguage('Tigrinya', 'ትግርኛ'),
  AppLanguage('Tok Pisin', 'Tok Pisin'),
  AppLanguage('Tongan', 'Lea fakatonga'),
  AppLanguage('Tsonga', 'Xitsonga'),
  AppLanguage('Turkish', 'Türkçe'),
  AppLanguage('Turkmen', 'Türkmençe'),
  AppLanguage('Tuvaluan', 'Te Ggana Tuuvalu'),
  AppLanguage('Ukrainian', 'Українська'),
  AppLanguage('Urdu', 'اردو'),
  AppLanguage('Uzbek', 'Oʻzbekcha'),
  AppLanguage('Venda', 'Tshivenḓa'),
  AppLanguage('Vietnamese', 'Tiếng Việt'),
  AppLanguage('Xhosa', 'isiXhosa'),
  AppLanguage('Zulu', 'isiZulu'),
];

/// Holds the fan's chosen language (English by default), saved on the
/// phone. The app is only written in English for now, so the choice is
/// remembered for when translations arrive.
class LanguageController extends ValueNotifier<String> {
  LanguageController() : super(englishLanguage.name);

  static const _key = 'app_language';

  /// Loads the saved choice. Call once before the app starts.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = prefs.getString(_key) ?? englishLanguage.name;
    } catch (_) {
      // Storage unavailable: stay on English.
    }
  }

  Future<void> select(String name) async {
    if (name == value) return;
    value = name;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, name);
    } catch (_) {
      // Not saved; the choice still shows until the app closes.
    }
  }
}

/// The one language controller for the whole app.
final languageController = LanguageController();
