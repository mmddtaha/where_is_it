import 'package:material_ui/material_ui.dart';
import 'package:where_is_it/database/database.dart';

void main(List<String> args) async{
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDatabase();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
    );
  }
}
