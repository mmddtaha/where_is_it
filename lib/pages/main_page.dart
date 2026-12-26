import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';
import 'package:where_is_it/const/strings.dart';
import 'package:where_is_it/database/database.dart';
import 'package:where_is_it/database/database_request.dart';
import 'package:where_is_it/database/entities/thing.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.language});

  // Gets language of this app
  final Language language;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    // the Database is not Future yet, after future change DatabaseRequest to Future<DatabaseRequest> with async
    DatabaseRequest thingsRequest = Database.getAllThings();
    if (thingsRequest is DatabaseRequestSuccess) {
      List<Thing> things = thingsRequest.data;
      return Scaffold(
        appBar: AppBar(
          title: Text(getString(Strings.where_is_it, widget.language)),
          centerTitle: true,
          backgroundColor: Colors.white.withValues(alpha: 0.0),
        ),
        body: Directionality(
          textDirection: widget.language == Language.persian
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
            child: Builder(
              // I used Builder instead of things.isEmpty ? Widget : Widget.
              builder: (context) {
                if (things.isEmpty) {
                  return Center(
                    child: Text(getString(Strings.empty, widget.language)),
                  );
                }
                return ListView.builder(
                  itemCount: things.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(things[index].name),
                      subtitle: Text(
                        "${getString(Strings.inn, widget.language)}: ${things[index].place}",
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCreateDialog(
            context,
            widget.language,
            () => setState(() {}),
          ),
          child: Icon(Icons.add),
        ),
      );
    }
    return Text('error ${(thingsRequest as DatabaseRequestFailed).errorMessage}');
  }
}

void _showCreateDialog(
  BuildContext context,
  Language language,
  VoidCallback callback,
) {

  //TextFields
  final nameController = TextEditingController();
  final nameFocus = FocusNode();
  final nameErrorSignal = Signal<String?>(null);

  final placeController = TextEditingController();
  final placeFocus = FocusNode();
  final placeErrorSignal = Signal<String?>(null);

  final descriptionController = TextEditingController();
  final descriptionFocus = FocusNode();
  final descriptionErrorSignal = Signal<String?>(null);

  // Buttons
  final addButtonIsLoading = Signal<bool>(false);
  void _dispose(){
    nameErrorSignal.dispose();
    placeErrorSignal.dispose();
    descriptionErrorSignal.dispose();
    nameFocus.dispose();
    placeFocus.dispose();
    descriptionFocus.dispose();
    nameController.dispose();
    placeController.dispose();
    descriptionController.dispose();
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return PopScope(
        canPop: false,
        child: Directionality(
          textDirection: language == Language.persian
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: AlertDialog(
            title: Text(getString(Strings.add_new_thing, language)),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SignalBuilder(
                    builder: (context) {
                      return TextField(
                        expands: false,
                        controller: nameController,
                        autofocus: true,
                        focusNode: nameFocus,
                        decoration: InputDecoration(
                          hintText: '${getString(Strings.name, language)}*',
                          errorText: nameErrorSignal.value,
                        ),
                        onSubmitted: (value) {
                          if (value.isEmpty) {
                            nameErrorSignal.value = getString(
                              Strings.required,
                              language,
                            );
                            nameFocus.requestFocus();
                            return;
                          } else if (nameErrorSignal.value != null) {
                            nameErrorSignal.value = null;
                          }
                          placeFocus.requestFocus();
                        },
                      );
                    },
                  ),
                  SignalBuilder(
                    builder: (context) {
                      return TextField(
                        expands: false,
                        controller: placeController,
                        focusNode: placeFocus,
                        decoration: InputDecoration(
                          hintText: '${getString(Strings.place, language)}*',
                          errorText: placeErrorSignal.value,
                        ),
                        onSubmitted: (value) {
                          if (value.isEmpty) {
                            placeErrorSignal.value = getString(
                              Strings.required,
                              language,
                            );
                            placeFocus.requestFocus();
                            return;
                          } else if (placeErrorSignal.value != null) {
                            placeErrorSignal.value = null;
                          }
                          descriptionFocus.requestFocus();
                        },
                      );
                    },
                  ),
                  SignalBuilder(
                    builder: (context) {
                      return TextField(
                        expands: false,
                        minLines: 1,
                        maxLines: 5,
                        controller: descriptionController,
                        focusNode: descriptionFocus,
                        decoration: InputDecoration(
                          hintText: getString(Strings.description, language),
                          errorText: descriptionErrorSignal.value,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _dispose();
                  Navigator.pop(dialogContext);
                },
                child: Text(getString(Strings.cancel, language)),
              ),
              SignalBuilder(
                builder: (context) {
                  return FilledButton(
                    onPressed:addButtonIsLoading.value ? null : () async{
                      String name = nameController.text.trim();
                      String place = placeController.text.trim();
                      String description = descriptionController.text.trim();
                      if (name.isEmpty || place.isEmpty) {
                        if (name.isEmpty) {
                          nameErrorSignal.value = getString(
                            Strings.required,
                            language,
                          );
                        } else {
                          nameErrorSignal.value = null;
                        }
                        if (place.isEmpty) {
                          placeErrorSignal.value = getString(
                            Strings.required,
                            language,
                          );
                        } else {
                          placeErrorSignal.value = null;
                        }
                        return;
                      }
                      nameErrorSignal.value = null;
                      placeErrorSignal.value = null;
                      //Loading starts
                      addButtonIsLoading.value = true;
                      DatabaseRequest putRequest = Database.putThing(
                        Thing(
                          name: name,
                          place: place,
                          description: description.isEmpty ? null : description,
                        ),
                      );
                      if (putRequest is DatabaseRequestSuccess) {
                        _dispose();
                        Navigator.pop(dialogContext);
                        callback();
                      } else if (putRequest is DatabaseRequestFailed) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(putRequest.errorMessage)),
                        );
                      }
                      // Loading ends
                      addButtonIsLoading.value = false;
                    },
                    child: addButtonIsLoading.value ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator()) : Text(getString(Strings.add, language)),
                  );
                }
              ),
            ],
          ),
        ),
      );
    },
  );
}
