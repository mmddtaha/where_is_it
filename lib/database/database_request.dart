abstract class DatabaseRequest {}
class DatabaseRequestFailed extends DatabaseRequest{
  String errorMessage;
  DatabaseRequestFailed(this.errorMessage);
}
class DatabaseRequestSuccess<T> extends DatabaseRequest{
  T? data;
  DatabaseRequestSuccess({this.data});
}