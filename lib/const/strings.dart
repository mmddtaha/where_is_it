class Strings {
  static final LangString where_is_it = LangString(english: 'Where is it?', persian: 'کجا گذاشتم؟');
  static final LangString empty = LangString(english: 'Empty!', persian: 'خالی!');
  static final LangString add_new_thing = LangString(english: 'Add new thing', persian: 'افزودن شی جدید');
  static final LangString name = LangString(english: "Name", persian: 'نام');
  static final LangString place = LangString(english: "Place", persian: 'مکان');
  static final LangString description = LangString(english: "Description", persian: 'توضیحات');
  static final LangString add = LangString(english: "Add", persian: 'افزودن');
  static final LangString cancel = LangString(english: "Cancel", persian: 'لغو');
  static final LangString required = LangString(english: "Required", persian: 'الزامیست');
  static final LangString inn = LangString(english: "in", persian: 'در');
}
class LangString{
  final String persian;
  final String english;
  LangString({required this.english, required this.persian});
}
enum Language{
  persian,
  english
}
String getString(LangString langString, Language language){
  return language == Language.persian ? langString.persian : langString.english;
}