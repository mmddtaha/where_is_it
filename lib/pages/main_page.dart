import 'package:material_ui/material_ui.dart';
import 'package:where_is_it/const/strings.dart';
import 'package:where_is_it/database/database.dart';
import 'package:where_is_it/database/database_request.dart';
import 'package:where_is_it/database/entities/thing.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.language});
  final Language language;
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    DatabaseRequest thingsRequest = Database.getAllThings();
    if(thingsRequest is DatabaseRequestSuccess){
      List<Thing> things = thingsRequest.data;
      return Scaffold(
        appBar: AppBar(
          title: Text(getString(Strings.where_is_it, widget.language)),
          centerTitle: true,
          backgroundColor: Colors.white.withValues(alpha: 0.0),
        ),
        body: Directionality(
            textDirection: widget.language == Language.persian ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
              child: Builder(
                builder: (context) {
                  if(things.isEmpty) return Center(child: Text(getString(Strings.empty, widget.language)),);
                  return ListView.builder(
                    itemCount: things.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(things[index].name),
                        subtitle: Text("${getString(Strings.inn, widget.language)}: ${things[index].place}"),
                      );
                    },
                  );
                }
              )
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCreateDialog(context, widget.language, () => setState((){}),),
          child: Icon(Icons.add),
        ),
      ); 
    }
    return Text('error');
  }
}

void _showCreateDialog(BuildContext context, Language language, Function callback){
  final nameController = TextEditingController();
  final nameFocus = FocusNode();
  String? nameError;

  final placeController = TextEditingController();
  final placeFocus = FocusNode();
  String? placeError;

  final descriptionController = TextEditingController();
  final descriptionFocus = FocusNode();
  String? descriptionError;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (context, setState) {
            return Directionality(
              textDirection: language == Language.persian ? TextDirection.rtl : TextDirection.ltr,
              child: AlertDialog(
                title: Text(getString(Strings.add_new_thing, language)),
                content: SizedBox(
                  width: 300,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        expands: false,
                        controller: nameController,
                        autofocus: true,
                        focusNode: nameFocus,
                        decoration: InputDecoration(
                          hintText: '${getString(Strings.name, language)}*',
                          errorText: nameError
                        ),
                        onSubmitted: (value) {
                          if(value.isEmpty){
                            setState((){nameError = getString(Strings.required, language);});
                            nameFocus.requestFocus();
                            return;
                          }else if(nameError != null){
                            setState((){nameError = null;});
                          }
                          placeFocus.requestFocus();
                        },
                      ),
                      TextField(
                        expands: false,
                        controller: placeController,
                        focusNode: placeFocus,
                        decoration: InputDecoration(
                          hintText: '${getString(Strings.place, language)}*',
                          errorText: placeError
                        ),
                        onSubmitted: (value) {
                          if(value.isEmpty){
                            setState((){placeError = getString(Strings.required, language);});
                            placeFocus.requestFocus();
                            return;
                          }else if(placeError != null){
                            setState((){placeError = null;});
                          }
                          descriptionFocus.requestFocus();
                        },
                      ),
                      TextField(
                        expands: false,
                        minLines: 1,
                        maxLines: 5,
                        controller: descriptionController,
                        focusNode: descriptionFocus,
                        decoration: InputDecoration(
                          hintText: getString(Strings.description, language),
                          errorText: descriptionError
                        ),
                        onSubmitted: (value) {
                          if(value.isEmpty){
                            setState((){descriptionError = getString(Strings.required, language);});
                            descriptionFocus.requestFocus();
                            return;
                          }else if(descriptionError != null){
                            setState((){descriptionError = null;});
                          }
                          descriptionFocus.unfocus();
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      nameFocus.dispose();
                      placeFocus.dispose();
                      descriptionFocus.dispose();
                      nameController.dispose();
                      placeController.dispose();
                      descriptionController.dispose();
                      Navigator.pop(dialogContext);
                    },
                    child: Text(getString(Strings.cancel, language)),
                  ),
                  FilledButton(
                    onPressed: () {
                      String name = nameController.text.trim();
                      String place = placeController.text.trim();
                      String description = descriptionController.text.trim();
                      if(name.isEmpty || place.isEmpty){
                        if(name.isEmpty){
                          setState(() {
                            nameError = getString(Strings.required, language);
                          },);
                        }else{
                          setState((){
                            nameError = null;
                          });
                        }
                        if(place.isEmpty){
                          setState(() {
                            placeError = getString(Strings.required, language);
                          },);
                        }else{
                          setState((){
                            placeError = null;
                          });
                        }
                        return;
                      }
                      setState((){
                        nameError = null;
                        placeError = null;
                      });

                      DatabaseRequest putRequest = Database.putThing(Thing(
                        name: name,
                        place: place,
                        description: description.isEmpty ? null : description
                      ));

                      if(putRequest is DatabaseRequestSuccess){
                        Navigator.pop(dialogContext);
                        callback();
                      }else if(putRequest is DatabaseRequestFailed){
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(putRequest.errorMessage))
                        );
                      }
                    },
                    child: Text(getString(Strings.add, language)),
                  ),
                ],
              ),
            );
          }
        ),
      );
    },
  );
}
