import 'package:where_is_it/database/database_request.dart';
import 'package:where_is_it/database/entities/thing.dart';

import '../objectbox.g.dart';

late final Store store;
late final Box<Thing> thingsBox;

bool initialized = false;

Future<DatabaseRequest> initializeDatabase() async{
  if(initialized){
    return DatabaseRequestSuccess();
  }
  try{
    store = await openStore();
    thingsBox = store.box<Thing>();
    initialized = true;
    return DatabaseRequestSuccess();
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}

DatabaseRequest getAllThings(){
  if(!initialized) return DatabaseRequestFailed('DATABASE NOT INITIALIZED');
  try{
    return DatabaseRequestSuccess<List<Thing>>(data: thingsBox.getAll());
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}

DatabaseRequest getThingById(int id){
  if(!initialized) return DatabaseRequestFailed('DATABASE NOT INITIALIZED');
  try{
    Thing? thing = thingsBox.get(id);
    if(thing == null){
      return DatabaseRequestFailed('NOT FOUND CODE 001');
    }
    return DatabaseRequestSuccess<Thing>(data: thing);
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}

DatabaseRequest putThing(Thing thing){
  if(!initialized) return DatabaseRequestFailed('DATABASE NOT INITIALIZED');
  try{
    thingsBox.put(thing);
    return DatabaseRequestSuccess();
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}

DatabaseRequest editThingById(int id, {String? name, String? description, String? place}){
  if(!initialized) return DatabaseRequestFailed('DATABASE NOT INITIALIZED');
  try{
    DatabaseRequest getThing = getThingById(id);
    if(getThing is DatabaseRequestSuccess){
      Thing thing = getThing.data;
      thing.name = name ?? thing.name;
      thing.description = description ?? thing.description;
      thing.place = place ?? thing.place;
      DatabaseRequest putRequest = putThing(thing);
      return putRequest;
    }else if(getThing is DatabaseRequestFailed){
      return DatabaseRequestFailed(getThing.errorMessage);
    }else{
      return DatabaseRequestFailed('INTERNAL ERROR CODE 002');
    }
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}

DatabaseRequest deleteThingById(int id){
  if(!initialized) return DatabaseRequestFailed('DATABASE NOT INITIALIZED');
  try{
    bool deleteRequest = thingsBox.remove(id);
    if(deleteRequest){
      return DatabaseRequestSuccess();
    }else{
      return DatabaseRequestFailed('DELETE FAILED CODE 003');
    }
  }catch(e){
    return DatabaseRequestFailed(e.toString());
  }
}