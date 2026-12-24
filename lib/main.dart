import 'package:material_ui/material_ui.dart';
import 'package:where_is_it/const/strings.dart';
import 'package:where_is_it/database/database.dart';
import 'package:where_is_it/pages/main_page.dart';

void main(List<String> args) async{
  WidgetsFlutterBinding.ensureInitialized();

  await Database.initializeDatabase();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.language = Language.persian});
  final Language language;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: language == Language.persian ? TextDirection.rtl : TextDirection.ltr, child: MainPage(language: language)),
    );
  }
}
